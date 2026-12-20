package com.ecommerce.backend.modules.auth.dto.internal;

public record GoogleUserInfo(
        String googleId,
        String email,
        boolean emailVerified,
        String fullName,
        String avatarUrl
) {
}
