package com.ecommerce.backend.security;

import com.ecommerce.backend.modules.auth.dto.internal.GoogleUserInfo;

public interface GoogleTokenVerifier {

    GoogleUserInfo verify(String idToken);
}
