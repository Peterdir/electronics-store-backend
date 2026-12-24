package com.ecommerce.backend.modules.order.repository;

import com.ecommerce.backend.modules.dashboard.dto.response.OrderStatusStatResponse;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentMethod;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

@Repository
public interface OrderRepository extends JpaRepository<Order, Long> {

    @Query("select count(o) > 0 from Order o where o.id = :id and o.user is null and lower(trim(o.contactEmail)) = lower(:email)")
    boolean existsGuestOrderForEmail(@Param("id") Long id, @Param("email") String email);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM Order o WHERE o.id = :id")
    Optional<Order> findByIdForUpdate(@Param("id") Long id);

    @EntityGraph(attributePaths = {"user"})
    @Query("""
        SELECT o FROM Order o LEFT JOIN o.user u WHERE
        (:keyword IS NULL OR :keyword = '' OR
        LOWER(o.recipientName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
        LOWER(u.fullName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
        o.recipientPhone LIKE LOWER(CONCAT('%', :keyword, '%')) OR
        str(o.id) LIKE CONCAT('%', :keyword, '%')
        )
        AND (
            :orderStatus IS NULL
            OR (o.orderStatus = :orderStatus
                AND NOT EXISTS (SELECT r.id FROM ReturnRequest r WHERE r.order = o))
            OR (:orderStatus = com.ecommerce.backend.modules.order.enums.OrderStatus.RETURN_REQUESTED
                AND EXISTS (SELECT r.id FROM ReturnRequest r WHERE r.order = o
                            AND r.status = com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus.PENDING))
            OR (:orderStatus = com.ecommerce.backend.modules.order.enums.OrderStatus.RETURNED
                AND EXISTS (SELECT r.id FROM ReturnRequest r WHERE r.order = o
                            AND r.status = com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus.APPROVED)
                AND NOT EXISTS (SELECT r.id FROM ReturnRequest r WHERE r.order = o
                                AND r.status = com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus.PENDING))
            OR (:orderStatus = com.ecommerce.backend.modules.order.enums.OrderStatus.RETURN_REJECTED
                AND EXISTS (SELECT r.id FROM ReturnRequest r WHERE r.order = o
                            AND r.status = com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus.REJECTED)
                AND NOT EXISTS (SELECT r.id FROM ReturnRequest r WHERE r.order = o
                                AND r.status IN (
                                    com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus.PENDING,
                                    com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus.APPROVED)))
        )
        AND (:paymentStatus IS NULL OR :paymentStatus = o.paymentStatus)
        """)
    Page<Order> searchOrdersAdmin(
            @Param("keyword") String keyword,
            @Param("orderStatus") OrderStatus orderStatus,
            @Param("paymentStatus") PaymentStatus paymentStatus,
            Pageable pageable
    );

    Page<Order> findByUserId(Long userId, Pageable pageable);

    @Query("""
        SELECT o FROM Order o
        WHERE o.user.id = :userId
          AND (
              EXISTS (
                  SELECT r.id FROM ReturnRequest r
                  WHERE r.order = o AND r.status = :pendingStatus
              )
              OR o.orderStatus = :orderStatus
              AND NOT EXISTS (SELECT r.id FROM ReturnRequest r WHERE r.order = o)
          )
        """)
    Page<Order> findByUserIdWithPendingReturn(
            @Param("userId") Long userId,
            @Param("pendingStatus") ReturnStatus pendingStatus,
            @Param("orderStatus") OrderStatus orderStatus,
            Pageable pageable
    );

    @Query("""
        SELECT o FROM Order o
        WHERE o.user.id = :userId
          AND (
              EXISTS (
                  SELECT r.id FROM ReturnRequest r
                  WHERE r.order = o AND r.status = :targetReturnStatus
              )
              AND NOT EXISTS (
                  SELECT r.id FROM ReturnRequest r
                  WHERE r.order = o AND r.status IN :higherPriorityStatuses
              )
              OR o.orderStatus = :orderStatus
              AND NOT EXISTS (SELECT r.id FROM ReturnRequest r WHERE r.order = o)
          )
        """)
    Page<Order> findByUserIdWithReturnStatus(
            @Param("userId") Long userId,
            @Param("targetReturnStatus") ReturnStatus targetReturnStatus,
            @Param("higherPriorityStatuses") Collection<ReturnStatus> higherPriorityStatuses,
            @Param("orderStatus") OrderStatus orderStatus,
            Pageable pageable
    );

    @Query("""
        SELECT o FROM Order o
        WHERE o.user.id = :userId
          AND o.orderStatus = :orderStatus
          AND NOT EXISTS (SELECT r.id FROM ReturnRequest r WHERE r.order = o)
        """)
    Page<Order> findByUserIdAndOrderStatusWithoutReturnRequests(
            @Param("userId") Long userId,
            @Param("orderStatus") OrderStatus orderStatus,
            Pageable pageable
    );

    List<Order> findTop50ByPaymentMethodAndPaymentStatusAndOrderStatusAndPaymentDueAtLessThanEqualOrderByPaymentDueAtAsc(
            PaymentMethod paymentMethod,
            PaymentStatus paymentStatus,
            OrderStatus orderStatus,
            Instant now
    );

    @Query("""
        SELECT COUNT(o) FROM Order o
        WHERE o.user.id = :userId
          AND LOWER(TRIM(o.couponCode)) = LOWER(TRIM(:couponCode))
          AND o.orderStatus <> com.ecommerce.backend.modules.order.enums.OrderStatus.CANCELLED
    """)
    long countNonCancelledByUserIdAndCouponCode(@Param("userId") Long userId, @Param("couponCode") String couponCode);

    @Query("""
        SELECT COUNT(o) FROM Order o
        WHERE LOWER(TRIM(o.contactEmail)) = LOWER(TRIM(:contactEmail))
          AND LOWER(TRIM(o.couponCode)) = LOWER(TRIM(:couponCode))
          AND o.orderStatus <> com.ecommerce.backend.modules.order.enums.OrderStatus.CANCELLED
    """)
    long countNonCancelledByContactEmailAndCouponCode(
            @Param("contactEmail") String contactEmail,
            @Param("couponCode") String couponCode
    );

    @Query("""
        SELECT DISTINCT UPPER(TRIM(o.couponCode)) FROM Order o
        WHERE o.user.id = :userId
          AND o.couponCode IS NOT NULL
          AND TRIM(o.couponCode) <> ''
          AND o.orderStatus <> com.ecommerce.backend.modules.order.enums.OrderStatus.CANCELLED
    """)
    List<String> findUsedCouponCodesByUserId(@Param("userId") Long userId);

    @Query("""
        SELECT COALESCE(SUM(
            o.totalPrice - COALESCE((
                SELECT SUM(r.refundAmount)
                FROM ReturnRequest r
                WHERE r.order = o AND r.status = com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus.APPROVED
            ), 0)
        ), 0)
        FROM Order o
        WHERE o.createdAt >= :startDate AND o.createdAt <= :endDate
            AND (o.orderStatus IN (
                    com.ecommerce.backend.modules.order.enums.OrderStatus.DELIVERED,
                    com.ecommerce.backend.modules.order.enums.OrderStatus.RETURN_REQUESTED,
                    com.ecommerce.backend.modules.order.enums.OrderStatus.RETURNED,
                    com.ecommerce.backend.modules.order.enums.OrderStatus.RETURN_REJECTED
                )
            OR (o.paymentStatus = com.ecommerce.backend.modules.order.enums.PaymentStatus.PAID
                AND o.orderStatus <> com.ecommerce.backend.modules.order.enums.OrderStatus.CANCELLED))
    """)
    BigDecimal calculateTotalRevenue(@Param("startDate") Instant startDate, @Param("endDate") Instant endDate);

    @Query("""
        SELECT COUNT(o)
        FROM Order o
        WHERE o.createdAt >= :startDate AND o.createdAt <= :endDate
    """)
    Long countOrdersBetween(@Param("startDate") Instant startDate, @Param("endDate") Instant endDate);

    @Query(value = """
        SELECT 
            DATE_FORMAT(o.created_at, '%Y-%m-%d') AS orderDate,
            COALESCE(SUM(
                CASE 
                    WHEN o.order_status IN ('DELIVERED', 'RETURN_REQUESTED', 'RETURNED', 'RETURN_REJECTED')
                        OR (o.payment_status = 'PAID' AND o.order_status <> 'CANCELLED')
                        THEN GREATEST(0, o.total_price - COALESCE((
                            SELECT SUM(r.refund_amount)
                            FROM return_requests r
                            WHERE r.order_id = o.id AND r.status = 'APPROVED'
                        ), 0))
                        ELSE 0 
                END
            ), 0) AS dailyRevenue,
            COUNT(o.id) AS dailyOrders
        FROM orders o
        WHERE o.created_at >= :startDate AND o.created_at <= :endDate
        GROUP BY DATE_FORMAT(o.created_at, '%Y-%m-%d')
        ORDER BY orderDate ASC
    """, nativeQuery = true)
    List<Object[]> getDailyRevenueAndOrders(@Param("startDate") Instant startDate, @Param("endDate") Instant endDate);

    @Query("""
        SELECT new com.ecommerce.backend.modules.dashboard.dto.response.OrderStatusStatResponse(o.orderStatus, COUNT(o))
        FROM Order o
        WHERE o.createdAt >= :startDate AND o.createdAt <= :endDate
        GROUP BY o.orderStatus
    """)
    List<OrderStatusStatResponse> countOrdersByStatus(@Param("startDate") Instant startDate, @Param("endDate") Instant endDate);

    @Query(value = """
        SELECT 
            DATE_FORMAT(o.created_at, '%Y-%m-%d') AS reportDate,
            COUNT(o.id) AS totalOrders,
            COALESCE(SUM(o.subtotal), 0) AS grossRevenue,
            COALESCE(SUM(o.discount_amount), 0) AS discountAmount,
            COALESCE(SUM(o.shipping_fee), 0) AS shippingFee,
            COALESCE(SUM(
                GREATEST(0, o.total_price - COALESCE((
                    SELECT SUM(r.refund_amount)
                    FROM return_requests r
                    WHERE r.order_id = o.id AND r.status = 'APPROVED'
                ), 0))
            ), 0) AS netRevenue
        FROM orders o
        WHERE o.created_at >= :startDate AND o.created_at <= :endDate
            AND (o.order_status IN ('DELIVERED', 'RETURN_REQUESTED', 'RETURNED', 'RETURN_REJECTED')
                OR (o.payment_status = 'PAID' AND o.order_status <> 'CANCELLED'))
        GROUP BY DATE_FORMAT(o.created_at, '%Y-%m-%d')
        ORDER BY reportDate ASC
    """, nativeQuery = true)
    List<Object[]> getDailyRevenueReportData(@Param("startDate") Instant startDate, @Param("endDate") Instant endDate);
}
