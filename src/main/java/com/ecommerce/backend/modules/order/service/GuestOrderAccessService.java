package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.dto.internal.GuestOrderSessionGrant;

import java.time.Duration;

public interface GuestOrderAccessService {
    Duration SESSION_TTL = Duration.ofMinutes(30);

    void requestLink(Long orderId, String email, String ip);

    String issueLink(Order order);

    GuestOrderSessionGrant exchange(String token, String ip);

    void authorize(Long orderId, String token);

    void revoke(String token);

}
