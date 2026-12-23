package com.ecommerce.backend.modules.coupon.repository;

import com.ecommerce.backend.modules.coupon.entity.Coupon;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.Optional;

public interface CouponRepository extends JpaRepository<Coupon, Long> {
    Boolean existsByCode(String code);

    Optional<Coupon> findByCode(String code);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT c FROM Coupon c WHERE c.id = :id")
    Optional<Coupon> findByIdForUpdate(@Param("id") Long id);

    @Modifying
    @Query("""
        UPDATE Coupon c
        SET c.usedCount = COALESCE(c.usedCount, 0) + 1, c.updatedAt = :now
        WHERE c.id = :id
            AND c.isActive = true
            AND (c.startDate IS NULL OR c.startDate <= :now)
            AND (c.endDate IS NULL OR c.endDate >= :now)
            AND (c.usageLimit IS NULL OR COALESCE(c.usedCount, 0) < c.usageLimit)
            """)
    int incrementUsedCountIfAvailable(@Param("id") Long id, @Param("now") Instant now);

    @Modifying
    @Query("""
        UPDATE Coupon c
        SET c.usedCount = COALESCE(c.usedCount, 0) - 1, c.updatedAt = :now
        WHERE c.code = :code
            AND COALESCE(c.usedCount, 0) > 0
            """)
    int decrementUsedCountByCode(@Param("code") String code, @Param("now") Instant now);
}
