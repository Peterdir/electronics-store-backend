package com.ecommerce.backend.modules.auth.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.DuplicateResourceException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.common.service.MailService;
import com.ecommerce.backend.modules.auth.dto.internal.GoogleUserInfo;
import com.ecommerce.backend.modules.auth.dto.request.*;
import com.ecommerce.backend.modules.auth.dto.response.AuthResponse;
import com.ecommerce.backend.modules.auth.dto.response.MessageResponse;
import com.ecommerce.backend.modules.auth.entity.User;
import com.ecommerce.backend.modules.auth.enums.AuthProvider;
import com.ecommerce.backend.modules.auth.enums.Role;
import com.ecommerce.backend.modules.auth.enums.UserStatus;
import com.ecommerce.backend.modules.auth.repository.UserRepository;
import com.ecommerce.backend.security.GoogleTokenVerifier;
import com.ecommerce.backend.security.JwtService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.ValueOperations;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;

import java.time.Instant;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class AuthServiceImplTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @Mock
    private StringRedisTemplate redisTemplate;

    @Mock
    private ValueOperations<String, String> valueOperations;

    @Mock
    private MailService mailService;

    @Mock
    private JwtService jwtService;

    @Mock
    private JwtDecoder jwtDecoder;

    @Mock
    private GoogleTokenVerifier googleTokenVerifier;

    @InjectMocks
    private AuthServiceImpl authService;

    private User activeUser;
    private User pendingUser;

    @BeforeEach
    void setUp() {
        activeUser = User.builder()
                .id(1L)
                .email("active@example.com")
                .password("encoded_password")
                .status(UserStatus.ACTIVE)
                .role(Role.CUSTOMER)
                .build();

        pendingUser = User.builder()
                .id(2L)
                .email("pending@example.com")
                .password("encoded_password")
                .status(UserStatus.PENDING)
                .build();
    }

    // ==========================================
    // REGISTER TESTS
    // ==========================================

    @Test
    @DisplayName("Register: Should fail when passwords do not match")
    void register_Fail_PasswordMismatch() {
        RegisterRequest request = new RegisterRequest();
        request.setEmail("test@example.com");
        request.setPassword("password123");
        request.setConfirmPassword("password321");

        BadRequestException ex = assertThrows(BadRequestException.class, () -> authService.register(request));
        assertThat(ex.getMessage()).isEqualTo("Passwords do not match");
    }

    @Test
    @DisplayName("Register: Should fail when email is already registered and active")
    void register_Fail_AlreadyRegistered() {
        RegisterRequest request = new RegisterRequest();
        request.setEmail("active@example.com");
        request.setPassword("password");
        request.setConfirmPassword("password");
        
        when(userRepository.findByEmail(request.getEmail())).thenReturn(Optional.of(activeUser));

        DuplicateResourceException ex = assertThrows(DuplicateResourceException.class, () -> authService.register(request));
        assertThat(ex.getMessage()).isEqualTo("This email is already registered.");
    }

    @Test
    @DisplayName("Register: Should update and resend verification if user is pending")
    void register_Success_PendingUser() {
        RegisterRequest request = new RegisterRequest();
        request.setEmail("pending@example.com");
        request.setPassword("new_password");
        request.setConfirmPassword("new_password");
        
        when(userRepository.findByEmail(request.getEmail())).thenReturn(Optional.of(pendingUser));
        when(passwordEncoder.encode(anyString())).thenReturn("encoded_new_password");
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);

        MessageResponse response = authService.register(request);

        assertThat(response.getMessage()).contains("Registration updated");
        verify(userRepository, times(1)).save(pendingUser);
        verify(mailService, times(1)).sendVerificationEmail(eq("pending@example.com"), anyString());
    }

    @Test
    @DisplayName("Register: Should create new user successfully")
    void register_Success_NewUser() {
        RegisterRequest request = new RegisterRequest();
        request.setEmail("new@example.com");
        request.setPassword("password");
        request.setConfirmPassword("password");
        
        when(userRepository.findByEmail(request.getEmail())).thenReturn(Optional.empty());
        when(passwordEncoder.encode(anyString())).thenReturn("encoded_password");
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);

        MessageResponse response = authService.register(request);

        assertThat(response.getMessage()).contains("Registration successful");
        verify(userRepository, times(1)).save(any(User.class));
        verify(mailService, times(1)).sendVerificationEmail(eq("new@example.com"), anyString());
    }

    // ==========================================
    // LOGIN TESTS
    // ==========================================

    @Test
    @DisplayName("Login: Should fail on invalid email")
    void login_Fail_InvalidEmail() {
        LoginRequest request = new LoginRequest();
        request.setEmail("wrong@example.com");
        request.setPassword("password");
        
        when(userRepository.findByEmail(request.getEmail())).thenReturn(Optional.empty());

        ResourceNotFoundException ex = assertThrows(ResourceNotFoundException.class, () -> authService.login(request));
        assertThat(ex.getMessage()).isEqualTo("Invalid email or password.");
    }

    @Test
    @DisplayName("Login: Should fail on wrong password")
    void login_Fail_WrongPassword() {
        LoginRequest request = new LoginRequest();
        request.setEmail("active@example.com");
        request.setPassword("wrong_password");
        
        when(userRepository.findByEmail(request.getEmail())).thenReturn(Optional.of(activeUser));
        when(passwordEncoder.matches("wrong_password", "encoded_password")).thenReturn(false);

        BadRequestException ex = assertThrows(BadRequestException.class, () -> authService.login(request));
        assertThat(ex.getMessage()).isEqualTo("Invalid email or password.");
    }

    @Test
    @DisplayName("Login: Should fail if user is pending")
    void login_Fail_PendingUser() {
        LoginRequest request = new LoginRequest();
        request.setEmail("pending@example.com");
        request.setPassword("password");
        
        when(userRepository.findByEmail(request.getEmail())).thenReturn(Optional.of(pendingUser));
        when(passwordEncoder.matches("password", "encoded_password")).thenReturn(true);

        BadRequestException ex = assertThrows(BadRequestException.class, () -> authService.login(request));
        assertThat(ex.getMessage()).contains("This account is not verified yet");
    }

    @Test
    @DisplayName("Login: Should return token on successful login")
    void login_Success() {
        LoginRequest request = new LoginRequest();
        request.setEmail("active@example.com");
        request.setPassword("password");
        
        when(userRepository.findByEmail(request.getEmail())).thenReturn(Optional.of(activeUser));
        when(passwordEncoder.matches("password", "encoded_password")).thenReturn(true);
        when(jwtService.generateToken(activeUser)).thenReturn("mocked.jwt.token");

        AuthResponse response = authService.login(request);

        assertThat(response.getAccessToken()).isEqualTo("mocked.jwt.token");
        assertThat(response.getTokenType()).isEqualTo("Bearer");
        assertThat(response.getUser().getEmail()).isEqualTo("active@example.com");
    }

    // ==========================================
    // VERIFY EMAIL TESTS
    // ==========================================

    @Test
    @DisplayName("Verify Email: Should fail on invalid/expired token")
    void verifyEmail_Fail_InvalidToken() {
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);
        when(valueOperations.get("verify:invalid-token")).thenReturn(null);

        BadRequestException ex = assertThrows(BadRequestException.class, () -> authService.verifyEmail("invalid-token"));
        assertThat(ex.getMessage()).contains("expired or is invalid");
    }

    @Test
    @DisplayName("Verify Email: Should activate user and return token")
    void verifyEmail_Success() {
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);
        when(valueOperations.get("verify:valid-token")).thenReturn("pending@example.com");
        when(userRepository.findByEmail("pending@example.com")).thenReturn(Optional.of(pendingUser));
        when(jwtService.generateToken(pendingUser)).thenReturn("new.jwt.token");

        AuthResponse response = authService.verifyEmail("valid-token");

        assertThat(pendingUser.getStatus()).isEqualTo(UserStatus.ACTIVE);
        verify(userRepository, times(1)).save(pendingUser);
        verify(redisTemplate, times(1)).delete("verify:valid-token");
        assertThat(response.getAccessToken()).isEqualTo("new.jwt.token");
    }

    // ==========================================
    // LOGOUT TESTS
    // ==========================================

    @Test
    @DisplayName("Logout: Should blacklist valid token")
    void logout_Success() {
        String token = "Bearer valid.jwt.token";
        Jwt mockJwt = mock(Jwt.class);
        when(jwtDecoder.decode("valid.jwt.token")).thenReturn(mockJwt);
        when(mockJwt.getExpiresAt()).thenReturn(Instant.now().plusSeconds(3600)); // expires in 1 hour
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);

        authService.logout(token);

        verify(valueOperations, times(1)).set(eq("blacklist:valid.jwt.token"), eq("logged_out"), anyLong(), any());
    }

    // ==========================================
    // FORGOT PASSWORD TESTS
    // ==========================================

    @Test
    @DisplayName("Forgot Password: Should send reset email for active user")
    void forgotPassword_Success() {
        ForgotPasswordRequest request = new ForgotPasswordRequest();
        request.setEmail("active@example.com");
        
        when(userRepository.findByEmail("active@example.com")).thenReturn(Optional.of(activeUser));
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);

        MessageResponse response = authService.forgotPassword(request);

        assertThat(response.getMessage()).contains("If the email is registered, a reset link has been sent");
        verify(valueOperations, times(1)).set(anyString(), eq("active@example.com"), eq(1L), any());
        verify(mailService, times(1)).sendPasswordResetEmail(eq("active@example.com"), anyString());
    }

    // ==========================================
    // RESET PASSWORD TESTS
    // ==========================================

    @Test
    @DisplayName("Reset Password: Should fail on password mismatch")
    void resetPassword_Fail_PasswordMismatch() {
        ResetPasswordRequest request = new ResetPasswordRequest();
        request.setToken("valid-token");
        request.setNewPassword("new_pass");
        request.setConfirmPassword("diff_pass");
        
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);
        when(valueOperations.get("reset_password:valid-token")).thenReturn("active@example.com");
        when(userRepository.findByEmail("active@example.com")).thenReturn(Optional.of(activeUser));

        BadRequestException ex = assertThrows(BadRequestException.class, () -> authService.resetPassword(request));
        assertThat(ex.getMessage()).isEqualTo("Passwords do not match.");
    }

    @Test
    @DisplayName("Reset Password: Should succeed and save new password")
    void resetPassword_Success() {
        ResetPasswordRequest request = new ResetPasswordRequest();
        request.setToken("valid-token");
        request.setNewPassword("new_pass");
        request.setConfirmPassword("new_pass");
        
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);
        when(valueOperations.get("reset_password:valid-token")).thenReturn("active@example.com");
        when(userRepository.findByEmail("active@example.com")).thenReturn(Optional.of(activeUser));
        when(passwordEncoder.encode("new_pass")).thenReturn("encoded_new_pass");

        MessageResponse response = authService.resetPassword(request);

        assertThat(activeUser.getPassword()).isEqualTo("encoded_new_pass");
        verify(userRepository, times(1)).save(activeUser);
        verify(redisTemplate, times(1)).delete("reset_password:valid-token");
        assertThat(response.getMessage()).isEqualTo("Password reset successfully.");
    }

    // ==========================================
    // GOOGLE SIGN-IN TESTS
    // ==========================================

    @Test
    @DisplayName("Login: Should fail with helpful message for Google-only account without local password")
    void login_Fail_GoogleAccountWithoutPassword() {
        User googleOnlyUser = User.builder()
                .id(10L)
                .email("googleonly@example.com")
                .password(null)
                .googleId("sub-google-only")
                .authProvider(AuthProvider.GOOGLE)
                .status(UserStatus.ACTIVE)
                .role(Role.CUSTOMER)
                .build();

        LoginRequest request = new LoginRequest();
        request.setEmail("googleonly@example.com");
        request.setPassword("anyPassword");

        when(userRepository.findByEmail("googleonly@example.com")).thenReturn(Optional.of(googleOnlyUser));

        BadRequestException ex = assertThrows(BadRequestException.class, () -> authService.login(request));
        assertThat(ex.getMessage()).contains("Google Sign-In");
        verifyNoInteractions(passwordEncoder);
    }

    @Test
    @DisplayName("Google Login: Should create new ACTIVE CUSTOMER account for first-time Google user")
    void loginWithGoogle_Success_NewCustomer() {
        GoogleLoginRequest request = new GoogleLoginRequest("valid.google.token");
        GoogleUserInfo googleInfo = new GoogleUserInfo(
                "google-sub-001",
                "new.google@example.com",
                true,
                "Nguyen Google",
                "https://lh3.googleusercontent.com/a/avatar"
        );

        when(googleTokenVerifier.verify("valid.google.token")).thenReturn(googleInfo);
        when(userRepository.findByGoogleId("google-sub-001")).thenReturn(Optional.empty());
        when(userRepository.findByEmail("new.google@example.com")).thenReturn(Optional.empty());
        when(jwtService.generateToken(any(User.class))).thenReturn("app.jwt.new");

        AuthResponse response = authService.loginWithGoogle(request);

        ArgumentCaptor<User> userCaptor = ArgumentCaptor.forClass(User.class);
        verify(userRepository).save(userCaptor.capture());
        User saved = userCaptor.getValue();

        assertThat(saved.getEmail()).isEqualTo("new.google@example.com");
        assertThat(saved.getPassword()).isNull();
        assertThat(saved.getGoogleId()).isEqualTo("google-sub-001");
        assertThat(saved.getAuthProvider()).isEqualTo(AuthProvider.GOOGLE);
        assertThat(saved.getFullName()).isEqualTo("Nguyen Google");
        assertThat(saved.getAvatarUrl()).isEqualTo("https://lh3.googleusercontent.com/a/avatar");
        assertThat(saved.getRole()).isEqualTo(Role.CUSTOMER);
        assertThat(saved.getStatus()).isEqualTo(UserStatus.ACTIVE);

        assertThat(response.getAccessToken()).isEqualTo("app.jwt.new");
        assertThat(response.getTokenType()).isEqualTo("Bearer");
        assertThat(response.getUser().getAuthProvider()).isEqualTo(AuthProvider.GOOGLE);
        assertThat(response.getUser().isHasPassword()).isFalse();
    }

    @Test
    @DisplayName("Google Login: Should sign in returning Google user without overwriting profile")
    void loginWithGoogle_Success_ReturningGoogleUser() {
        User existingGoogleUser = User.builder()
                .id(11L)
                .email("returning@example.com")
                .password(null)
                .googleId("google-sub-002")
                .authProvider(AuthProvider.GOOGLE)
                .fullName("Custom User Name")
                .avatarUrl("https://existing.avatar/img.png")
                .role(Role.CUSTOMER)
                .status(UserStatus.ACTIVE)
                .build();

        GoogleUserInfo googleInfo = new GoogleUserInfo(
                "google-sub-002",
                "returning@example.com",
                true,
                "Google Profile Name",
                "https://lh3.googleusercontent.com/a/new-avatar"
        );

        when(googleTokenVerifier.verify("token")).thenReturn(googleInfo);
        when(userRepository.findByGoogleId("google-sub-002")).thenReturn(Optional.of(existingGoogleUser));
        when(jwtService.generateToken(existingGoogleUser)).thenReturn("app.jwt.returning");

        AuthResponse response = authService.loginWithGoogle(new GoogleLoginRequest("token"));

        assertThat(response.getAccessToken()).isEqualTo("app.jwt.returning");
        assertThat(existingGoogleUser.getFullName()).isEqualTo("Custom User Name");
        assertThat(existingGoogleUser.getAvatarUrl()).isEqualTo("https://existing.avatar/img.png");
        verify(userRepository, never()).save(any());
    }

    @Test
    @DisplayName("Google Login: Should link existing ACTIVE LOCAL customer while preserving password")
    void loginWithGoogle_Success_LinkActiveLocalCustomer() {
        GoogleUserInfo googleInfo = new GoogleUserInfo(
                "google-sub-003",
                "active@example.com",
                true,
                "Active User",
                "https://lh3.googleusercontent.com/a/pic"
        );

        when(googleTokenVerifier.verify("token")).thenReturn(googleInfo);
        when(userRepository.findByGoogleId("google-sub-003")).thenReturn(Optional.empty());
        when(userRepository.findByEmail("active@example.com")).thenReturn(Optional.of(activeUser));
        when(jwtService.generateToken(activeUser)).thenReturn("app.jwt.linked");

        AuthResponse response = authService.loginWithGoogle(new GoogleLoginRequest("token"));

        assertThat(activeUser.getGoogleId()).isEqualTo("google-sub-003");
        assertThat(activeUser.getPassword()).isEqualTo("encoded_password");
        assertThat(activeUser.getAuthProvider()).isEqualTo(AuthProvider.LOCAL);
        assertThat(activeUser.getFullName()).isEqualTo("Active User");
        assertThat(activeUser.getAvatarUrl()).isEqualTo("https://lh3.googleusercontent.com/a/pic");
        verify(userRepository).save(activeUser);
        assertThat(response.getAccessToken()).isEqualTo("app.jwt.linked");
        assertThat(response.getUser().isHasPassword()).isTrue();
    }

    @Test
    @DisplayName("Google Login: Should activate PENDING local user and clear unverified password")
    void loginWithGoogle_Success_ActivatePendingUserAndClearPassword() {
        GoogleUserInfo googleInfo = new GoogleUserInfo(
                "google-sub-004",
                "pending@example.com",
                true,
                "Pending User",
                null
        );

        when(googleTokenVerifier.verify("token")).thenReturn(googleInfo);
        when(userRepository.findByGoogleId("google-sub-004")).thenReturn(Optional.empty());
        when(userRepository.findByEmail("pending@example.com")).thenReturn(Optional.of(pendingUser));
        when(jwtService.generateToken(pendingUser)).thenReturn("app.jwt.activated");

        AuthResponse response = authService.loginWithGoogle(new GoogleLoginRequest("token"));

        assertThat(pendingUser.getStatus()).isEqualTo(UserStatus.ACTIVE);
        assertThat(pendingUser.getPassword()).isNull();
        assertThat(pendingUser.getGoogleId()).isEqualTo("google-sub-004");
        assertThat(pendingUser.getAuthProvider()).isEqualTo(AuthProvider.GOOGLE);
        verify(userRepository).save(pendingUser);
        assertThat(response.getAccessToken()).isEqualTo("app.jwt.activated");
        assertThat(response.getUser().isHasPassword()).isFalse();
    }

    @Test
    @DisplayName("Google Login: Should reject locked (INACTIVE) customer account")
    void loginWithGoogle_Fail_LockedAccount() {
        User lockedUser = User.builder()
                .id(12L)
                .email("locked@example.com")
                .googleId("google-sub-locked")
                .role(Role.CUSTOMER)
                .status(UserStatus.INACTIVE)
                .build();

        GoogleUserInfo googleInfo = new GoogleUserInfo("google-sub-locked", "locked@example.com", true, "Locked", null);

        when(googleTokenVerifier.verify("token")).thenReturn(googleInfo);
        when(userRepository.findByGoogleId("google-sub-locked")).thenReturn(Optional.of(lockedUser));

        BadRequestException ex = assertThrows(BadRequestException.class,
                () -> authService.loginWithGoogle(new GoogleLoginRequest("token")));
        assertThat(ex.getMessage()).contains("locked");
        verify(jwtService, never()).generateToken(any());
    }

    @Test
    @DisplayName("Google Login: Should reject internal roles (ADMIN/MANAGER/STAFF)")
    void loginWithGoogle_Fail_InternalRoleBlocked() {
        User adminUser = User.builder()
                .id(13L)
                .email("admin@example.com")
                .password("encoded")
                .role(Role.ADMIN)
                .status(UserStatus.ACTIVE)
                .build();

        GoogleUserInfo googleInfo = new GoogleUserInfo("google-sub-admin", "admin@example.com", true, "Admin", null);

        when(googleTokenVerifier.verify("token")).thenReturn(googleInfo);
        when(userRepository.findByGoogleId("google-sub-admin")).thenReturn(Optional.empty());
        when(userRepository.findByEmail("admin@example.com")).thenReturn(Optional.of(adminUser));

        BadRequestException ex = assertThrows(BadRequestException.class,
                () -> authService.loginWithGoogle(new GoogleLoginRequest("token")));
        assertThat(ex.getMessage()).contains("only available for customer accounts");
        verify(userRepository, never()).save(any());
        verify(jwtService, never()).generateToken(any());
    }

    @Test
    @DisplayName("Google Login: Should reject when email is already linked to a different Google ID")
    void loginWithGoogle_Fail_ConflictingGoogleId() {
        activeUser.setGoogleId("different-google-sub");
        GoogleUserInfo googleInfo = new GoogleUserInfo("new-google-sub", "active@example.com", true, "User", null);

        when(googleTokenVerifier.verify("token")).thenReturn(googleInfo);
        when(userRepository.findByGoogleId("new-google-sub")).thenReturn(Optional.empty());
        when(userRepository.findByEmail("active@example.com")).thenReturn(Optional.of(activeUser));

        BadRequestException ex = assertThrows(BadRequestException.class,
                () -> authService.loginWithGoogle(new GoogleLoginRequest("token")));
        assertThat(ex.getMessage()).contains("already linked to another Google account");
        verify(userRepository, never()).save(any());
    }

    @Test
    @DisplayName("Google Login: Should recover gracefully on concurrent first-login race condition")
    void loginWithGoogle_Success_ConcurrentRaceCondition() {
        GoogleUserInfo googleInfo = new GoogleUserInfo("google-sub-race", "race@example.com", true, "Race User", null);
        User concurrentlyCreated = User.builder()
                .id(99L)
                .email("race@example.com")
                .googleId("google-sub-race")
                .authProvider(AuthProvider.GOOGLE)
                .fullName("Race User")
                .role(Role.CUSTOMER)
                .status(UserStatus.ACTIVE)
                .build();

        when(googleTokenVerifier.verify("token")).thenReturn(googleInfo);
        when(userRepository.findByGoogleId("google-sub-race"))
                .thenReturn(Optional.empty())
                .thenReturn(Optional.of(concurrentlyCreated));
        when(userRepository.findByEmail("race@example.com")).thenReturn(Optional.empty());
        when(userRepository.save(any(User.class))).thenThrow(new DataIntegrityViolationException("Duplicate entry"));
        when(jwtService.generateToken(concurrentlyCreated)).thenReturn("app.jwt.race");

        AuthResponse response = authService.loginWithGoogle(new GoogleLoginRequest("token"));

        assertThat(response.getAccessToken()).isEqualTo("app.jwt.race");
        assertThat(response.getUser().getId()).isEqualTo(99L);
    }
}
