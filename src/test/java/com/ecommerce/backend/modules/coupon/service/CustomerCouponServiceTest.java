package com.ecommerce.backend.modules.coupon.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.modules.auth.entity.User;
import com.ecommerce.backend.modules.auth.repository.UserRepository;
import com.ecommerce.backend.modules.coupon.entity.CollectedCoupon;
import com.ecommerce.backend.modules.coupon.entity.Coupon;
import com.ecommerce.backend.modules.coupon.enums.DiscountType;
import com.ecommerce.backend.modules.coupon.repository.CollectedCouponRepository;
import com.ecommerce.backend.modules.coupon.repository.CouponRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class CustomerCouponServiceTest {
    @Mock CouponRepository couponRepository;
    @Mock CollectedCouponRepository collectedRepository;
    @Mock UserRepository userRepository;
    @InjectMocks CustomerCouponServiceImpl service;

    Coupon coupon() {
        return Coupon.builder().id(11L).code("SAVE10").discountType(DiscountType.PERCENTAGE)
                .discountValue(10.0).minOrderValue(BigDecimal.valueOf(200000))
                .isActive(true).usageLimit(100).usedCount(3)
                .startDate(Instant.now().minusSeconds(3600)).endDate(Instant.now().plusSeconds(3600)).build();
    }

    @Test void offersExcludeDisabledFutureExpiredAndExhaustedCoupons() {
        var valid = coupon();
        var disabled = coupon(); disabled.setIsActive(false);
        var future = coupon(); future.setStartDate(Instant.now().plusSeconds(60));
        var expired = coupon(); expired.setEndDate(Instant.now().minusSeconds(60));
        var exhausted = coupon(); exhausted.setUsedCount(100);
        when(couponRepository.findAll()).thenReturn(List.of(valid, disabled, future, expired, exhausted));
        var result = service.getAvailableCoupons();
        assertEquals(1, result.size());
        assertEquals(97, result.getFirst().getRemainingUses());
        assertNull(result.getFirst().getCollectedAt());
    }

    @Test void collectingSavesToAuthenticatedUserWithoutConsumingUsage() {
        var coupon = coupon();
        when(couponRepository.findByIdForUpdate(11L)).thenReturn(Optional.of(coupon));
        when(collectedRepository.findByUserIdAndCouponId(7L, 11L)).thenReturn(Optional.empty());
        when(userRepository.findById(7L)).thenReturn(Optional.of(User.builder().id(7L).build()));
        when(collectedRepository.save(any())).thenAnswer(invocation -> invocation.getArgument(0));
        var result = service.collect(7L, 11L);
        assertTrue(result.isAvailable());
        assertNotNull(result.getCollectedAt());
        assertEquals(3, coupon.getUsedCount());
        verify(collectedRepository).save(argThat(saved -> saved.getUser().getId().equals(7L) && saved.getCoupon() == coupon));
        verify(couponRepository).findByIdForUpdate(11L);
        verifyNoMoreInteractions(couponRepository);
    }

    @Test void repeatedCollectionIsIdempotentEvenWhenCouponLaterExpires() {
        var coupon = coupon(); coupon.setIsActive(false);
        var savedAt = Instant.now().minusSeconds(3600);
        when(couponRepository.findByIdForUpdate(11L)).thenReturn(Optional.of(coupon));
        when(collectedRepository.findByUserIdAndCouponId(7L, 11L)).thenReturn(Optional.of(
                CollectedCoupon.builder().coupon(coupon).collectedAt(savedAt).build()));
        var result = service.collect(7L, 11L);
        assertEquals(savedAt, result.getCollectedAt());
        assertFalse(result.isAvailable());
        verify(collectedRepository, never()).save(any());
        verifyNoInteractions(userRepository);
    }

    @Test void unavailableCouponsCannotBeCollected() {
        for (int scenario = 0; scenario < 4; scenario++) {
            var coupon = coupon();
            switch (scenario) {
                case 0 -> coupon.setIsActive(false);
                case 1 -> coupon.setStartDate(Instant.now().plusSeconds(60));
                case 2 -> coupon.setEndDate(Instant.now().minusSeconds(60));
                case 3 -> coupon.setUsedCount(100);
            }
            when(couponRepository.findByIdForUpdate(11L)).thenReturn(Optional.of(coupon));
            when(collectedRepository.findByUserIdAndCouponId(7L, 11L)).thenReturn(Optional.empty());
            assertThrows(BadRequestException.class, () -> service.collect(7L, 11L));
        }
        verify(collectedRepository, never()).save(any());
    }

    @Test void missingCouponIsRejected() {
        when(couponRepository.findByIdForUpdate(11L)).thenReturn(Optional.empty());
        assertThrows(ResourceNotFoundException.class, () -> service.collect(7L, 11L));
        verifyNoInteractions(collectedRepository, userRepository);
    }

    @Test void mineIsScopedToUserAndKeepsUnavailableCouponsWithCurrentStatus() {
        var expired = coupon(); expired.setEndDate(Instant.now().minusSeconds(60));
        var savedAt = Instant.now().minusSeconds(7200);
        when(collectedRepository.findByUserIdOrderByCollectedAtDesc(7L)).thenReturn(List.of(
                CollectedCoupon.builder().coupon(expired).collectedAt(savedAt).build()));
        var result = service.getCollectedCoupons(7L);
        assertEquals(1, result.size());
        assertFalse(result.getFirst().isAvailable());
        assertEquals(savedAt, result.getFirst().getCollectedAt());
        verify(collectedRepository).findByUserIdOrderByCollectedAtDesc(7L);
    }
}
