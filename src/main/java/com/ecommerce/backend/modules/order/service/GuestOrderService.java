package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.order.dto.response.OrderDetailUserResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderPaymentResponse;

public interface GuestOrderService {
    OrderDetailUserResponse detail(Long orderId, String token);

    OrderDetailUserResponse cancel(Long orderId, String token, String reason);

    OrderPaymentResponse pay(Long orderId, String token);
}
