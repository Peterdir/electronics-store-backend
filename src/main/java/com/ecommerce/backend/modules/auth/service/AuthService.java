package com.ecommerce.backend.modules.auth.service;

import com.ecommerce.backend.modules.auth.dto.request.*;
import com.ecommerce.backend.modules.auth.dto.response.AuthResponse;
import com.ecommerce.backend.modules.auth.dto.response.MessageResponse;

public interface AuthService {
    MessageResponse register(RegisterRequest request);

    AuthResponse verifyEmail(String token);

    MessageResponse resendVerification(ResendVerificationRequest request);

    AuthResponse login(LoginRequest request);

    AuthResponse loginWithGoogle(GoogleLoginRequest request);

    void logout(String token);

    MessageResponse forgotPassword(ForgotPasswordRequest request);

    MessageResponse resetPassword(ResetPasswordRequest request);
}
