package com.ecommerce.backend.security;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.modules.auth.dto.internal.GoogleUserInfo;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.RSASSASigner;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;

import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.interfaces.RSAPrivateKey;
import java.security.interfaces.RSAPublicKey;
import java.time.Instant;
import java.util.Date;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertThrows;

@DisplayName("GoogleTokenVerifierImpl Unit Test Suite")
class GoogleTokenVerifierImplTest {

    private static final String CLIENT_ID = "1234567890-test.apps.googleusercontent.com";

    private static RSAPublicKey publicKey;
    private static RSAPrivateKey privateKey;
    private static RSAPrivateKey wrongPrivateKey;

    @BeforeAll
    static void initKeys() throws Exception {
        KeyPairGenerator keyGen = KeyPairGenerator.getInstance("RSA");
        keyGen.initialize(2048);

        KeyPair validPair = keyGen.generateKeyPair();
        publicKey = (RSAPublicKey) validPair.getPublic();
        privateKey = (RSAPrivateKey) validPair.getPrivate();

        KeyPair otherPair = keyGen.generateKeyPair();
        wrongPrivateKey = (RSAPrivateKey) otherPair.getPrivate();
    }

    private GoogleTokenVerifierImpl createVerifier(Set<String> allowedClientIds) {
        NimbusJwtDecoder decoder = NimbusJwtDecoder.withPublicKey(publicKey).build();
        decoder.setJwtValidator(GoogleTokenVerifierImpl.createValidator(allowedClientIds));
        return new GoogleTokenVerifierImpl(decoder, allowedClientIds);
    }

    private String signToken(JWTClaimsSet claims, RSAPrivateKey signingKey) throws Exception {
        SignedJWT signedJWT = new SignedJWT(new JWSHeader(JWSAlgorithm.RS256), claims);
        signedJWT.sign(new RSASSASigner(signingKey));
        return signedJWT.serialize();
    }

    private JWTClaimsSet.Builder validClaimsBuilder() {
        Instant now = Instant.now();
        return new JWTClaimsSet.Builder()
                .issuer("https://accounts.google.com")
                .audience(CLIENT_ID)
                .subject("google-sub-12345")
                .issueTime(Date.from(now.minusSeconds(10)))
                .expirationTime(Date.from(now.plusSeconds(3600)))
                .claim("email", "  Customer.Google@Example.COM  ")
                .claim("email_verified", true)
                .claim("name", "  Nguyen Van Google  ")
                .claim("picture", "https://lh3.googleusercontent.com/a/avatar-url");
    }

    @Test
    @DisplayName("Should verify valid RS256 Google ID token and extract normalized user info")
    void verify_Success() throws Exception {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of(CLIENT_ID));
        String token = signToken(validClaimsBuilder().build(), privateKey);

        GoogleUserInfo userInfo = verifier.verify(token);

        assertThat(userInfo.googleId()).isEqualTo("google-sub-12345");
        assertThat(userInfo.email()).isEqualTo("customer.google@example.com");
        assertThat(userInfo.emailVerified()).isTrue();
        assertThat(userInfo.fullName()).isEqualTo("Nguyen Van Google");
        assertThat(userInfo.avatarUrl()).isEqualTo("https://lh3.googleusercontent.com/a/avatar-url");
    }

    @Test
    @DisplayName("Should accept accounts.google.com issuer without https prefix")
    void verify_Success_AlternateGoogleIssuer() throws Exception {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of(CLIENT_ID));
        String token = signToken(validClaimsBuilder().issuer("accounts.google.com").build(), privateKey);

        GoogleUserInfo userInfo = verifier.verify(token);

        assertThat(userInfo.googleId()).isEqualTo("google-sub-12345");
    }

    @Test
    @DisplayName("Should ignore non-http(s) avatar URL")
    void verify_Success_SanitizesUnsafeAvatarUrl() throws Exception {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of(CLIENT_ID));
        String token = signToken(validClaimsBuilder().claim("picture", "javascript:alert(1)").build(), privateKey);

        GoogleUserInfo userInfo = verifier.verify(token);

        assertThat(userInfo.avatarUrl()).isNull();
    }

    @Test
    @DisplayName("Should fail when client ID is not configured")
    void verify_Fail_NotConfigured() {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of());

        BadRequestException ex = assertThrows(BadRequestException.class, () -> verifier.verify("any.token.value"));
        assertThat(ex.getMessage()).contains("not configured");
    }

    @Test
    @DisplayName("Should fail when token audience does not match client ID")
    void verify_Fail_WrongAudience() throws Exception {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of(CLIENT_ID));
        String token = signToken(validClaimsBuilder().audience("other-client-id.apps.googleusercontent.com").build(), privateKey);

        BadRequestException ex = assertThrows(BadRequestException.class, () -> verifier.verify(token));
        assertThat(ex.getMessage()).isEqualTo("Invalid or expired Google ID token.");
    }

    @Test
    @DisplayName("Should fail when token issuer is not Google")
    void verify_Fail_WrongIssuer() throws Exception {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of(CLIENT_ID));
        String token = signToken(validClaimsBuilder().issuer("https://evil.example.com").build(), privateKey);

        BadRequestException ex = assertThrows(BadRequestException.class, () -> verifier.verify(token));
        assertThat(ex.getMessage()).isEqualTo("Invalid or expired Google ID token.");
    }

    @Test
    @DisplayName("Should fail when token is expired")
    void verify_Fail_ExpiredToken() throws Exception {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of(CLIENT_ID));
        Instant past = Instant.now().minusSeconds(600);
        String token = signToken(validClaimsBuilder()
                .issueTime(Date.from(past.minusSeconds(60)))
                .expirationTime(Date.from(past))
                .build(), privateKey);

        BadRequestException ex = assertThrows(BadRequestException.class, () -> verifier.verify(token));
        assertThat(ex.getMessage()).isEqualTo("Invalid or expired Google ID token.");
    }

    @Test
    @DisplayName("Should fail when token signature is invalid")
    void verify_Fail_InvalidSignature() throws Exception {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of(CLIENT_ID));
        String token = signToken(validClaimsBuilder().build(), wrongPrivateKey);

        BadRequestException ex = assertThrows(BadRequestException.class, () -> verifier.verify(token));
        assertThat(ex.getMessage()).isEqualTo("Invalid or expired Google ID token.");
    }

    @Test
    @DisplayName("Should fail when Google email is not verified")
    void verify_Fail_EmailNotVerified() throws Exception {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of(CLIENT_ID));
        String token = signToken(validClaimsBuilder().claim("email_verified", false).build(), privateKey);

        BadRequestException ex = assertThrows(BadRequestException.class, () -> verifier.verify(token));
        assertThat(ex.getMessage()).isEqualTo("Google account email is not verified.");
    }

    @Test
    @DisplayName("Should fail when token is missing email claim")
    void verify_Fail_MissingEmail() throws Exception {
        GoogleTokenVerifierImpl verifier = createVerifier(Set.of(CLIENT_ID));
        String token = signToken(validClaimsBuilder().claim("email", null).build(), privateKey);

        BadRequestException ex = assertThrows(BadRequestException.class, () -> verifier.verify(token));
        assertThat(ex.getMessage()).isEqualTo("Google account email is unavailable.");
    }
}
