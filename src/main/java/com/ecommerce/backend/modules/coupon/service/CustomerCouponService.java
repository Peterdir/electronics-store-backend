package com.ecommerce.backend.modules.coupon.service;

import com.ecommerce.backend.modules.coupon.dto.response.CustomerCouponResponse;

import java.util.List;

public interface CustomerCouponService {

    List<CustomerCouponResponse> getAvailableCoupons();

    List<CustomerCouponResponse> getCollectedCoupons(Long userId);

    CustomerCouponResponse collect(Long userId, Long couponId);
}
