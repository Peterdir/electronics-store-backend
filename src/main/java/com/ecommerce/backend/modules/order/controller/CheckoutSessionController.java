package com.ecommerce.backend.modules.order.controller;

import com.ecommerce.backend.modules.order.constant.CheckoutHeaders;
import com.ecommerce.backend.modules.order.dto.request.CheckoutSessionQuoteRequest;
import com.ecommerce.backend.modules.order.dto.request.CreateCheckoutSessionRequest;
import com.ecommerce.backend.modules.order.dto.response.CheckoutSessionQuoteResponse;
import com.ecommerce.backend.modules.order.dto.response.CheckoutSessionResponse;
import com.ecommerce.backend.modules.order.service.CheckoutSessionService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.util.Objects;

@RestController
@RequestMapping("/api/checkout-sessions")
@RequiredArgsConstructor
public class CheckoutSessionController {

    private final CheckoutSessionService checkoutSessionService;

    @PostMapping
    public ResponseEntity<CheckoutSessionResponse> createOrReuseSession(
            @AuthenticationPrincipal Jwt jwt,
            @RequestHeader(value = CheckoutHeaders.GUEST_CHECKOUT_TOKEN, required = false) String guestToken,
            @Valid @RequestBody(required = false) CreateCheckoutSessionRequest request,
            HttpServletRequest httpRequest
    ) {
        Long userId = extractUserId(jwt);
        String clientIp = extractClientIp(httpRequest);
        return ResponseEntity.ok(checkoutSessionService.createOrReuseSession(userId, guestToken, clientIp, request));
    }

    @GetMapping("/{id}")
    public ResponseEntity<CheckoutSessionResponse> getSession(
            @AuthenticationPrincipal Jwt jwt,
            @RequestHeader(value = CheckoutHeaders.GUEST_CHECKOUT_TOKEN, required = false) String guestToken,
            @PathVariable Long id
    ) {
        Long userId = extractUserId(jwt);
        return ResponseEntity.ok(checkoutSessionService.getSession(id, userId, guestToken));
    }

    @PostMapping("/{id}/quote")
    public ResponseEntity<CheckoutSessionQuoteResponse> quoteSession(
            @AuthenticationPrincipal Jwt jwt,
            @RequestHeader(value = CheckoutHeaders.GUEST_CHECKOUT_TOKEN, required = false) String guestToken,
            @PathVariable Long id,
            @Valid @RequestBody(required = false) CheckoutSessionQuoteRequest request
    ) {
        Long userId = extractUserId(jwt);
        return ResponseEntity.ok(checkoutSessionService.quoteSession(id, userId, guestToken, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> releaseSession(
            @AuthenticationPrincipal Jwt jwt,
            @RequestHeader(value = CheckoutHeaders.GUEST_CHECKOUT_TOKEN, required = false) String guestToken,
            @PathVariable Long id
    ) {
        Long userId = extractUserId(jwt);
        checkoutSessionService.releaseSession(id, userId, guestToken);
        return ResponseEntity.noContent().build();
    }

    private Long extractUserId(Jwt jwt) {
        if (jwt == null) {
            return null;
        }
        return Long.valueOf(Objects.requireNonNull(jwt.getSubject(), "JWT subject must not be null"));
    }

    private String extractClientIp(HttpServletRequest request) {
        if (request == null) {
            return "unknown";
        }
        String forwarded = request.getHeader(CheckoutHeaders.FORWARDED_FOR);
        if (StringUtils.hasText(forwarded)) {
            return forwarded.split(",")[0].trim();
        }
        return request.getRemoteAddr();
    }
}
