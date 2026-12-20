package com.ecommerce.backend.modules.auth.service;

import com.ecommerce.backend.modules.auth.dto.request.ChangePasswordRequest;
import com.ecommerce.backend.modules.auth.dto.request.SetPasswordRequest;
import com.ecommerce.backend.modules.auth.dto.request.UpdateProfileRequest;
import com.ecommerce.backend.modules.auth.dto.response.UserAdminResponse;
import com.ecommerce.backend.modules.auth.dto.response.UserProfileResponse;
import com.ecommerce.backend.modules.auth.enums.Role;
import com.ecommerce.backend.modules.auth.enums.UserStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface UserService {
    Page<UserAdminResponse> getAdminUsers(String keyword, Pageable pageable);

    String changeUserStatus(Long id, UserStatus status);

    String changeUserRole(Long id, Role role);

    UserAdminResponse getUserDetails(Long id);

    UserProfileResponse getUserProfile(Long id);

    void updateUserProfile(Long id, UpdateProfileRequest request);

    void changePassword(String email, ChangePasswordRequest request);

    void setPassword(Long userId, SetPasswordRequest request);
}
