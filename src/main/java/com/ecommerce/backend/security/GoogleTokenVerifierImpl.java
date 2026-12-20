package com.ecommerce.backend.security;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.modules.auth.dto.internal.GoogleUserInfo;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jose.jws.SignatureAlgorithm;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.JwtTimestampValidator;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.time.Duration;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Slf4j
public class GoogleTokenVerifierImpl implements GoogleTokenVerifier {

    private static final Set<String> VALID_ISSUERS = Set.of(
            "https://accounts.google.com",
            "accounts.google.com"
    );

    private static final int MAX_AVATAR_URL_LENGTH = 500;

    private final Set<String> allowedClientIds;
    private final JwtDecoder googleJwtDecoder;

    @Autowired
    public GoogleTokenVerifierImpl(
            @Value("${app.google.client-id:}") String clientIds,
            @Value("${app.google.jwk-set-uri:https://www.googleapis.com/oauth2/v3/certs}") String jwkSetUri
    ) {
        this.allowedClientIds = parseClientIds(clientIds);
        this.googleJwtDecoder = buildJwkSetDecoder(jwkSetUri, this.allowedClientIds);
    }

    GoogleTokenVerifierImpl(JwtDecoder googleJwtDecoder, Set<String> allowedClientIds) {
        this.allowedClientIds = allowedClientIds == null ? Set.of() : Set.copyOf(allowedClientIds);
        this.googleJwtDecoder = googleJwtDecoder;
    }

    @Override
    public GoogleUserInfo verify(String idToken) {
        if (allowedClientIds.isEmpty()) {
            log.error("Google Sign-In attempted but app.google.client-id is not configured.");
            throw new BadRequestException("Google Sign-In is not configured on this server.");
        }

        if (idToken == null || idToken.isBlank()) {
            throw new BadRequestException("Google ID token is required.");
        }

        Jwt jwt;
        try {
            jwt = googleJwtDecoder.decode(idToken.trim());
        } catch (JwtException ex) {
            log.warn("Invalid Google ID token: {}", ex.getMessage());
            throw new BadRequestException("Invalid or expired Google ID token.");
        }

        String googleId = trimToNull(jwt.getSubject());
        if (googleId == null) {
            throw new BadRequestException("Google ID token is missing subject.");
        }

        String email = trimToNull(jwt.getClaimAsString("email"));
        if (email == null) {
            throw new BadRequestException("Google account email is unavailable.");
        }

        if (!isEmailVerified(jwt.getClaim("email_verified"))) {
            throw new BadRequestException("Google account email is not verified.");
        }

        String fullName = trimToNull(jwt.getClaimAsString("name"));
        String avatarUrl = sanitizeAvatarUrl(jwt.getClaimAsString("picture"));

        return new GoogleUserInfo(
                googleId,
                email.toLowerCase(Locale.ROOT),
                true,
                fullName,
                avatarUrl
        );
    }

    static OAuth2TokenValidator<Jwt> createValidator(Set<String> allowedClientIds) {
        OAuth2TokenValidator<Jwt> timestampValidator = new JwtTimestampValidator();

        OAuth2TokenValidator<Jwt> issuerValidator = jwt -> {
            String issuer = jwt.getClaimAsString("iss");
            if (issuer != null && VALID_ISSUERS.contains(issuer)) {
                return OAuth2TokenValidatorResult.success();
            }
            return OAuth2TokenValidatorResult.failure(
                    new OAuth2Error("invalid_token", "Invalid Google token issuer.", null)
            );
        };

        OAuth2TokenValidator<Jwt> audienceValidator = jwt -> {
            List<String> audiences = jwt.getAudience();
            if (audiences != null && audiences.stream().anyMatch(allowedClientIds::contains)) {
                return OAuth2TokenValidatorResult.success();
            }
            return OAuth2TokenValidatorResult.failure(
                    new OAuth2Error("invalid_token", "Google token audience does not match configured client ID.", null)
            );
        };

        return new DelegatingOAuth2TokenValidator<>(timestampValidator, issuerValidator, audienceValidator);
    }

    private static NimbusJwtDecoder buildJwkSetDecoder(String jwkSetUri, Set<String> allowedClientIds) {
        SimpleClientHttpRequestFactory requestFactory = new SimpleClientHttpRequestFactory();
        requestFactory.setConnectTimeout(Duration.ofSeconds(5));
        requestFactory.setReadTimeout(Duration.ofSeconds(5));

        RestTemplate restTemplate = new RestTemplate(requestFactory);

        NimbusJwtDecoder decoder = NimbusJwtDecoder.withJwkSetUri(jwkSetUri)
                .jwsAlgorithm(SignatureAlgorithm.RS256)
                .restOperations(restTemplate)
                .build();

        decoder.setJwtValidator(createValidator(allowedClientIds));
        return decoder;
    }

    private static Set<String> parseClientIds(String clientIds) {
        if (clientIds == null || clientIds.isBlank()) {
            return Set.of();
        }
        return Arrays.stream(clientIds.split(","))
                .map(String::trim)
                .filter(id -> !id.isEmpty())
                .collect(Collectors.toUnmodifiableSet());
    }

    private static boolean isEmailVerified(Object claim) {
        if (claim instanceof Boolean verified) {
            return verified;
        }
        if (claim instanceof String verifiedStr) {
            return Boolean.parseBoolean(verifiedStr);
        }
        return false;
    }

    private static String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private static String sanitizeAvatarUrl(String rawUrl) {
        String url = trimToNull(rawUrl);
        if (url == null || url.length() > MAX_AVATAR_URL_LENGTH) {
            return null;
        }
        String lower = url.toLowerCase(Locale.ROOT);
        if (!lower.startsWith("https://") && !lower.startsWith("http://")) {
            return null;
        }
        return url;
    }
}
