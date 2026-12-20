package com.ecommerce.backend.modules.auth.controller;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.GlobalExceptionHandler;
import com.ecommerce.backend.modules.auth.dto.request.GoogleLoginRequest;
import com.ecommerce.backend.modules.auth.dto.response.AuthResponse;
import com.ecommerce.backend.modules.auth.dto.response.UserResponse;
import com.ecommerce.backend.modules.auth.enums.AuthProvider;
import com.ecommerce.backend.modules.auth.enums.Role;
import com.ecommerce.backend.modules.auth.enums.UserStatus;
import com.ecommerce.backend.modules.auth.service.AuthService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@ExtendWith(MockitoExtension.class)
@DisplayName("AuthController Google Sign-In Tests")
class AuthControllerTest {

    @Mock
    private AuthService authService;

    @InjectMocks
    private AuthController authController;

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders.standaloneSetup(authController)
                .setControllerAdvice(new GlobalExceptionHandler())
                .build();
    }

    @Test
    @DisplayName("POST /api/auth/google should return 400 when idToken is blank")
    void loginWithGoogle_BlankIdToken_Returns400() throws Exception {
        mockMvc.perform(post("/api/auth/google")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"idToken\":\"   \"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.validationErrors.idToken").value("Google ID token is required."));

        verifyNoInteractions(authService);
    }

    @Test
    @DisplayName("POST /api/auth/google should return 200 with AuthResponse and string TSID")
    void loginWithGoogle_ValidToken_Returns200() throws Exception {
        long tsid = 9007199254740993L;
        AuthResponse authResponse = AuthResponse.builder()
                .accessToken("app.jwt.token")
                .tokenType("Bearer")
                .user(UserResponse.builder()
                        .id(tsid)
                        .email("customer@gmail.com")
                        .fullName("Nguyen Van A")
                        .status(UserStatus.ACTIVE)
                        .role(Role.CUSTOMER)
                        .authProvider(AuthProvider.GOOGLE)
                        .hasPassword(false)
                        .avatarUrl("https://lh3.googleusercontent.com/a/photo")
                        .build())
                .build();

        when(authService.loginWithGoogle(any(GoogleLoginRequest.class))).thenReturn(authResponse);

        mockMvc.perform(post("/api/auth/google")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"idToken\":\"valid.google.id.token\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.accessToken").value("app.jwt.token"))
                .andExpect(jsonPath("$.tokenType").value("Bearer"))
                .andExpect(jsonPath("$.user.id").value("9007199254740993"))
                .andExpect(jsonPath("$.user.email").value("customer@gmail.com"))
                .andExpect(jsonPath("$.user.fullName").value("Nguyen Van A"))
                .andExpect(jsonPath("$.user.authProvider").value("GOOGLE"))
                .andExpect(jsonPath("$.user.hasPassword").value(false))
                .andExpect(jsonPath("$.user.avatarUrl").value("https://lh3.googleusercontent.com/a/photo"));

        verify(authService).loginWithGoogle(new GoogleLoginRequest("valid.google.id.token"));
    }

    @Test
    @DisplayName("POST /api/auth/google should return 400 when service rejects Google token")
    void loginWithGoogle_InvalidToken_Returns400() throws Exception {
        when(authService.loginWithGoogle(any(GoogleLoginRequest.class)))
                .thenThrow(new BadRequestException("Invalid or expired Google ID token."));

        mockMvc.perform(post("/api/auth/google")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"idToken\":\"bad.token\"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Invalid or expired Google ID token."));
    }
}
