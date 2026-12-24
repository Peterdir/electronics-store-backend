package com.ecommerce.backend.modules.order.repository;

import com.ecommerce.backend.modules.order.entity.CheckoutSession;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionStatus;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface CheckoutSessionRepository extends JpaRepository<CheckoutSession, Long> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT s FROM CheckoutSession s WHERE s.id = :id")
    Optional<CheckoutSession> findByIdForUpdate(@Param("id") Long id);

    @EntityGraph(attributePaths = {"items"})
    @Query("SELECT s FROM CheckoutSession s WHERE s.id = :id")
    Optional<CheckoutSession> findWithItemsById(@Param("id") Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT s FROM CheckoutSession s WHERE s.userId = :userId AND s.status = :status ORDER BY s.createdAt DESC")
    List<CheckoutSession> findByUserIdAndStatusForUpdate(
            @Param("userId") Long userId,
            @Param("status") CheckoutSessionStatus status
    );

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT s FROM CheckoutSession s WHERE s.guestTokenHash = :guestTokenHash AND s.status = :status ORDER BY s.createdAt DESC")
    List<CheckoutSession> findByGuestTokenHashAndStatusForUpdate(
            @Param("guestTokenHash") String guestTokenHash,
            @Param("status") CheckoutSessionStatus status
    );

    List<CheckoutSession> findTop50ByStatusAndExpiresAtLessThanEqualOrderByExpiresAtAsc(
            CheckoutSessionStatus status,
            Instant now
    );

    @Query("""
            SELECT DISTINCT s.id FROM CheckoutSession s
            JOIN s.items i
            WHERE s.status = :status
              AND s.expiresAt <= :now
              AND i.productVariantId = :variantId
            ORDER BY s.expiresAt ASC
            """)
    List<Long> findExpiredSessionIdsByVariantId(
            @Param("status") CheckoutSessionStatus status,
            @Param("now") Instant now,
            @Param("variantId") Long variantId
    );
}
