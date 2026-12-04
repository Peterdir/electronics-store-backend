package com.ecommerce.backend.modules.coupon.controller;

import com.ecommerce.backend.modules.coupon.dto.response.CustomerCouponResponse;
import com.ecommerce.backend.modules.coupon.service.CustomerCouponService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequiredArgsConstructor
public class CustomerCouponController {
    private final CustomerCouponService service;

    @GetMapping("/api/coupon-offers")
    public List<CustomerCouponResponse> getOffers() {
        return service.getAvailableCoupons();
    }

    @GetMapping("/api/coupons/mine")
    public List<CustomerCouponResponse> getMine(@AuthenticationPrincipal Jwt jwt) {
        return service.getCollectedCoupons(Long.valueOf(jwt.getSubject()));
    }

    @PostMapping("/api/coupons/{id}/collect")
    public CustomerCouponResponse collect(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
        return service.collect(Long.valueOf(jwt.getSubject()), id);
    }
}
