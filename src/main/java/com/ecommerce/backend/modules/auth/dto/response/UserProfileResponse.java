package com.ecommerce.backend.modules.auth.dto.response;

import com.ecommerce.backend.modules.auth.enums.AuthProvider;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class UserProfileResponse {
    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long id;

    private String fullName;

    private String email;

    private String phone;

    private AuthProvider authProvider;

    @JsonProperty("hasPassword")
    private boolean hasPassword;

    private String avatarUrl;
}
