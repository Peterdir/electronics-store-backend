package com.ecommerce.backend.modules.auth.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.DuplicateResourceException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.common.mail.MailLinkLifetime;
import com.ecommerce.backend.common.service.MailService;
import com.ecommerce.backend.modules.auth.dto.internal.GoogleUserInfo;
import com.ecommerce.backend.modules.auth.dto.request.*;
import com.ecommerce.backend.modules.auth.dto.response.AuthResponse;
import com.ecommerce.backend.modules.auth.dto.response.MessageResponse;
import com.ecommerce.backend.modules.auth.dto.response.UserResponse;
import com.ecommerce.backend.modules.auth.entity.User;
import com.ecommerce.backend.modules.auth.enums.AuthProvider;
import com.ecommerce.backend.modules.auth.enums.Role;
import com.ecommerce.backend.modules.auth.enums.UserStatus;
import com.ecommerce.backend.modules.auth.repository.UserRepository;
import com.ecommerce.backend.security.GoogleTokenVerifier;
import com.ecommerce.backend.security.JwtService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.TimeUnit;

@Service
@RequiredArgsConstructor
@Slf4j
public class AuthServiceImpl implements AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final StringRedisTemplate redisTemplate;
    private final MailService mailService;
    private final JwtService jwtService;
    private final JwtDecoder jwtDecoder;
    private final GoogleTokenVerifier googleTokenVerifier;

    private static final String VERIFY_TOKEN_PREFIX = "verify:";

    @Override
    @Transactional
    public MessageResponse register(RegisterRequest request) {

        if (!request.getPassword().equals(request.getConfirmPassword())) {
            throw new BadRequestException("Passwords do not match");
        }

        String normalizedEmail = normalizeEmail(request.getEmail());
        Optional<User> existingUser = userRepository.findByEmail(normalizedEmail);

        if (existingUser.isPresent()) {
            User user = existingUser.get();

            if (user.getStatus() == UserStatus.PENDING) {
                user.setPassword(passwordEncoder.encode(request.getPassword()));
                user.setRole(Role.CUSTOMER);
                user.setAuthProvider(AuthProvider.LOCAL);
                userRepository.save(user);
                sendVerificationToken(user.getEmail());
                
                return MessageResponse.builder()
                        .message("Registration updated. Please check your email to verify your account.")
                        .build();
            } else {
                throw new DuplicateResourceException("This email is already registered.");
            }
        }

        User newUser = User.builder()
                .email(normalizedEmail)
                .password(passwordEncoder.encode(request.getPassword()))
                .authProvider(AuthProvider.LOCAL)
                .status(UserStatus.PENDING)
                .build();
        try {
            userRepository.save(newUser);
        } catch (DataIntegrityViolationException ex) {
            throw new DuplicateResourceException("This email is already registered.");
        }

        sendVerificationToken(newUser.getEmail());

        return MessageResponse.builder()
                .message("Registration successful. Please check your email to verify your account.")
                .build();
    }

    @Override
    public MessageResponse resendVerification(ResendVerificationRequest request) {
        User user = userRepository.findByEmail(normalizeEmail(request.getEmail()))
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        if (user.getStatus() == UserStatus.ACTIVE) {
            throw new BadRequestException("This account is already verified.");
        }

        sendVerificationToken(user.getEmail());

        return MessageResponse.builder()
                .message("Verification email has been resent. Please check your email.")
                .build();
    }

    @Override
    @Transactional
    public AuthResponse verifyEmail(String token) {
        String redisKey = VERIFY_TOKEN_PREFIX + token;
        String email = redisTemplate.opsForValue().get(redisKey);

        if (email == null) {
            throw new BadRequestException("This link has expired or is invalid.");
        }

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        user.setStatus(UserStatus.ACTIVE);
        userRepository.save(user);

        redisTemplate.delete(redisKey);

        return buildAuthResponse(user);
    }

    @Override
    public AuthResponse login(LoginRequest request) {
        String normalizedEmail = normalizeEmail(request.getEmail());
        User user = userRepository.findByEmail(normalizedEmail)
                .orElseThrow(() -> new ResourceNotFoundException("Invalid email or password."));

        if (!user.hasPassword()) {
            throw new BadRequestException("This account uses Google Sign-In. Please sign in with Google or reset your password.");
        }

        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new BadRequestException("Invalid email or password.");
        }

        if (user.getStatus() == UserStatus.PENDING) {
            throw new BadRequestException("This account is not verified yet. Please check your email.");
        }

        if (user.getStatus() == UserStatus.INACTIVE) {
            throw new BadRequestException("This account has been locked. Please contact support");
        }

        return buildAuthResponse(user);
    }

    @Override
    public AuthResponse loginWithGoogle(GoogleLoginRequest request) {
        GoogleUserInfo googleUser = googleTokenVerifier.verify(request.getIdToken());
        String normalizedEmail = normalizeEmail(googleUser.email());

        Optional<User> existingByGoogleId = userRepository.findByGoogleId(googleUser.googleId());
        if (existingByGoogleId.isPresent()) {
            return linkAndCompleteGoogleLogin(existingByGoogleId.get(), googleUser);
        }

        Optional<User> existingByEmail = userRepository.findByEmail(normalizedEmail);
        if (existingByEmail.isPresent()) {
            return linkAndCompleteGoogleLogin(existingByEmail.get(), googleUser);
        }

        User newUser = User.builder()
                .email(normalizedEmail)
                .password(null)
                .googleId(googleUser.googleId())
                .authProvider(AuthProvider.GOOGLE)
                .fullName(googleUser.fullName())
                .avatarUrl(googleUser.avatarUrl())
                .role(Role.CUSTOMER)
                .status(UserStatus.ACTIVE)
                .build();

        try {
            userRepository.save(newUser);
            return buildAuthResponse(newUser);
        } catch (DataIntegrityViolationException ex) {
            log.info("Concurrent Google login detected for email={}, retrying lookup", normalizedEmail);
            User existing = userRepository.findByGoogleId(googleUser.googleId())
                    .or(() -> userRepository.findByEmail(normalizedEmail))
                    .orElseThrow(() -> ex);
            return linkAndCompleteGoogleLogin(existing, googleUser);
        }
    }

    @Override
    public void logout(String token) {
        try {

            if (token != null && token.startsWith("Bearer ")) {
                token = token.substring(7);
            }

            Jwt jwt = jwtDecoder.decode(token);
            Instant expiresAt = jwt.getExpiresAt();

            if (expiresAt != null) {
                long timeToLive = Duration.between(Instant.now(), expiresAt).toMillis();

                if (timeToLive > 0) {
                    redisTemplate.opsForValue().set(
                            "blacklist:" + token,
                            "logged_out",
                            timeToLive,
                            TimeUnit.MILLISECONDS
                    );
                }
            }
        } catch (JwtException e) {
            log.debug("Logout called with invalid or expired token: {}", e.getMessage());
        }
    }

    @Override
    public MessageResponse forgotPassword(ForgotPasswordRequest request) {
        String normalizedEmail = normalizeEmail(request.getEmail());
        User user = userRepository.findByEmail(normalizedEmail)
                .orElseThrow(() -> new ResourceNotFoundException("Email not found."));

        if (user.getStatus() != UserStatus.ACTIVE) {
            throw new BadRequestException("Account is not active.");
        }

        String token = UUID.randomUUID().toString();
        String redisKey = "reset_password:" + token;

        redisTemplate.opsForValue().set(redisKey, user.getEmail(), MailLinkLifetime.PASSWORD_RESET_HOURS, TimeUnit.HOURS);

        mailService.sendPasswordResetEmail(user.getEmail(), token);

        return MessageResponse.builder()
                .message("If the email is registered, a reset link has been sent. Please check your email")
                .build();
    }

    @Override
    public MessageResponse resetPassword(ResetPasswordRequest request) {
        String email = redisTemplate.opsForValue().get("reset_password:" + request.getToken());

        if (email == null) {
            throw new BadRequestException("This link has expired or is invalid.");
        }

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Email not found."));

        if (user.getStatus() != UserStatus.ACTIVE) {
            throw new BadRequestException("Account is not active.");
        }

        if (!request.getNewPassword().equals(request.getConfirmPassword())) {
            throw new BadRequestException("Passwords do not match.");
        }

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));

        userRepository.save(user);

        redisTemplate.delete("reset_password:" + request.getToken());

        return MessageResponse.builder()
                .message("Password reset successfully.")
                .build();
    }

    private AuthResponse linkAndCompleteGoogleLogin(User user, GoogleUserInfo googleUser) {
        if (user.getRole() != Role.CUSTOMER) {
            throw new BadRequestException("Google Sign-In is only available for customer accounts.");
        }

        if (user.getStatus() == UserStatus.INACTIVE) {
            throw new BadRequestException("This account has been locked. Please contact support");
        }

        if (user.getGoogleId() != null && !user.getGoogleId().equals(googleUser.googleId())) {
            throw new BadRequestException("This email is already linked to another Google account.");
        }

        boolean modified = false;

        if (user.getGoogleId() == null) {
            user.setGoogleId(googleUser.googleId());
            modified = true;
        }

        if (user.getStatus() == UserStatus.PENDING) {
            user.setPassword(null);
            user.setAuthProvider(AuthProvider.GOOGLE);
            user.setStatus(UserStatus.ACTIVE);
            modified = true;
        }

        if ((user.getFullName() == null || user.getFullName().isBlank()) && googleUser.fullName() != null) {
            user.setFullName(googleUser.fullName());
            modified = true;
        }

        if ((user.getAvatarUrl() == null || user.getAvatarUrl().isBlank()) && googleUser.avatarUrl() != null) {
            user.setAvatarUrl(googleUser.avatarUrl());
            modified = true;
        }

        if (modified) {
            userRepository.save(user);
        }

        return buildAuthResponse(user);
    }

    private AuthResponse buildAuthResponse(User user) {
        String accessToken = jwtService.generateToken(user);

        UserResponse userResponse = UserResponse.builder()
                .id(user.getId())
                .email(user.getEmail())
                .fullName(user.getFullName())
                .status(user.getStatus())
                .role(user.getRole())
                .authProvider(user.getAuthProvider())
                .hasPassword(user.hasPassword())
                .avatarUrl(user.getAvatarUrl())
                .build();

        return AuthResponse.builder()
                .accessToken(accessToken)
                .tokenType("Bearer")
                .user(userResponse)
                .build();
    }

    private String normalizeEmail(String email) {
        return email == null ? null : email.trim().toLowerCase(Locale.ROOT);
    }

    private void sendVerificationToken(String email) {
        String token = UUID.randomUUID().toString();
        String redisKey = VERIFY_TOKEN_PREFIX + token;

        redisTemplate.opsForValue().set(redisKey, email, MailLinkLifetime.VERIFICATION_HOURS, TimeUnit.HOURS);

        mailService.sendVerificationEmail(email, token);
    }
}
