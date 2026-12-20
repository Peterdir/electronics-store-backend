package com.ecommerce.backend.modules.auth.dto.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonProperty;

import com.ecommerce.backend.modules.auth.enums.AuthProvider;
import com.ecommerce.backend.modules.auth.enums.Role;
import com.ecommerce.backend.modules.auth.enums.UserStatus;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class UserResponse {
    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long id;

    private String email;

    private String fullName;

    private UserStatus status;

    private Role role;

    private AuthProvider authProvider;

    @JsonProperty("hasPassword")
    private boolean hasPassword;

    private String avatarUrl;
}
