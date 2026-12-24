package com.ecommerce.backend.modules.coupon.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.modules.auth.repository.UserRepository;
import com.ecommerce.backend.modules.coupon.dto.response.CustomerCouponResponse;
import com.ecommerce.backend.modules.coupon.entity.CollectedCoupon;
import com.ecommerce.backend.modules.coupon.entity.Coupon;
import com.ecommerce.backend.modules.coupon.repository.CollectedCouponRepository;
import com.ecommerce.backend.modules.coupon.repository.CouponRepository;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.Instant;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CustomerCouponServiceImpl implements CustomerCouponService {
    private final CouponRepository couponRepository;
    private final CollectedCouponRepository collectedRepository;
    private final UserRepository userRepository;
    private final OrderRepository orderRepository;

    @Override
    public List<CustomerCouponResponse> getAvailableCoupons() {
        Instant now = Instant.now();
        return couponRepository.findAll().stream()
                .filter(coupon -> isAvailable(coupon, now))
                .sorted(Comparator.comparing(Coupon::getEndDate, Comparator.nullsLast(Comparator.naturalOrder()))
                        .thenComparing(Coupon::getId))
                .map(coupon -> toResponse(coupon, null, now)).toList();
    }

    @Override
    public List<CustomerCouponResponse> getCollectedCoupons(Long userId) {
        Instant now = Instant.now();
        Set<String> usedCodes = orderRepository != null
                ? new HashSet<>(orderRepository.findUsedCouponCodesByUserId(userId))
                : Set.of();
        return collectedRepository.findByUserIdOrderByCollectedAtDesc(userId).stream()
                .map(saved -> {
                    Coupon coupon = saved.getCoupon();
                    boolean used = coupon.getCode() != null
                            && usedCodes.contains(coupon.getCode().trim().toUpperCase(Locale.ROOT));
                    return toResponse(coupon, saved.getCollectedAt(), now, used);
                }).toList();
    }

    @Override
    @Transactional
    public CustomerCouponResponse collect(Long userId, Long couponId) {
        Coupon coupon = couponRepository.findByIdForUpdate(couponId)
                .orElseThrow(() -> new ResourceNotFoundException("Coupon not found."));

        Instant now = Instant.now();
        var existing = collectedRepository.findByUserIdAndCouponId(userId, couponId);
        if (existing.isPresent()) return toResponse(coupon, existing.get().getCollectedAt(), now);
        if (!isAvailable(coupon, now)) throw new BadRequestException("Mã giảm giá đã hết hiệu lực hoặc hết lượt sử dụng.");

        var user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found."));

        CollectedCoupon saved = collectedRepository.save(CollectedCoupon.builder()
                .user(user).coupon(coupon).collectedAt(now).build());
        return toResponse(coupon, saved.getCollectedAt(), now);
    }

    private boolean isAvailable(Coupon coupon, Instant now) {
        return Boolean.TRUE.equals(coupon.getIsActive())
                && (coupon.getStartDate() == null || !now.isBefore(coupon.getStartDate()))
                && (coupon.getEndDate() == null || !now.isAfter(coupon.getEndDate()))
                && (coupon.getUsageLimit() == null || usedCount(coupon) < coupon.getUsageLimit());
    }

    private int usedCount(Coupon coupon) {
        return coupon.getUsedCount() == null ? 0 : coupon.getUsedCount();
    }

    private CustomerCouponResponse toResponse(Coupon coupon, Instant collectedAt, Instant now) {
        return toResponse(coupon, collectedAt, now, false);
    }

    private CustomerCouponResponse toResponse(Coupon coupon, Instant collectedAt, Instant now, boolean usedByCurrentUser) {
        return CustomerCouponResponse.builder()
                .id(coupon.getId()).code(coupon.getCode())
                .discountType(coupon.getDiscountType()).discountValue(coupon.getDiscountValue())
                .minOrderValue(coupon.getMinOrderValue()).startDate(coupon.getStartDate()).endDate(coupon.getEndDate())
                .available(isAvailable(coupon, now))
                .usedByCurrentUser(usedByCurrentUser)
                .usageLimitPerUser(coupon.getUsageLimitPerUser())
                .remainingUses(coupon.getUsageLimit() == null ? null : Math.max(0, coupon.getUsageLimit() - usedCount(coupon)))
                .collectedAt(collectedAt).build();
    }
}
