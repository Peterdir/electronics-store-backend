package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.order.dto.request.CheckoutSessionQuoteRequest;
import com.ecommerce.backend.modules.order.dto.request.CreateCheckoutSessionRequest;
import com.ecommerce.backend.modules.order.dto.response.CheckoutSessionQuoteResponse;
import com.ecommerce.backend.modules.order.dto.response.CheckoutSessionResponse;

public interface CheckoutSessionService {

    CheckoutSessionResponse createOrReuseSession(
            Long userId,
            String guestToken,
            String clientIp,
            CreateCheckoutSessionRequest request
    );

    CheckoutSessionResponse getSession(Long sessionId, Long userId, String guestToken);

    CheckoutSessionQuoteResponse quoteSession(
            Long sessionId,
            Long userId,
            String guestToken,
            CheckoutSessionQuoteRequest request
    );

    void releaseSession(Long sessionId, Long userId, String guestToken);
}
