package com.ecommerce.backend.modules.coupon.repository;

import com.ecommerce.backend.modules.coupon.entity.CollectedCoupon;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface CollectedCouponRepository extends JpaRepository<CollectedCoupon, Long> {
    Optional<CollectedCoupon> findByUserIdAndCouponId(Long userId, Long couponId);

    @EntityGraph(attributePaths = "coupon")
    List<CollectedCoupon> findByUserIdOrderByCollectedAtDesc(Long userId);
}
