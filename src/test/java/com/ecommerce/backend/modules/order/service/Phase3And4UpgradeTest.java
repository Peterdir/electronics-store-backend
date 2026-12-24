package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.modules.auth.entity.User;
import com.ecommerce.backend.modules.auth.enums.Role;
import com.ecommerce.backend.modules.auth.enums.UserStatus;
import com.ecommerce.backend.modules.auth.repository.UserRepository;
import com.ecommerce.backend.modules.auth.service.UserServiceImpl;
import com.ecommerce.backend.modules.coupon.entity.CollectedCoupon;
import com.ecommerce.backend.modules.coupon.entity.Coupon;
import com.ecommerce.backend.modules.coupon.enums.DiscountType;
import com.ecommerce.backend.modules.coupon.repository.CollectedCouponRepository;
import com.ecommerce.backend.modules.coupon.repository.CouponRepository;
import com.ecommerce.backend.modules.coupon.service.CustomerCouponServiceImpl;
import com.ecommerce.backend.modules.inventory.dto.internal.StockBalanceProjection;
import com.ecommerce.backend.modules.inventory.entity.Inventory;
import com.ecommerce.backend.modules.inventory.repository.InventoryHistoryRepository;
import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.dto.request.UpdateOrderStatusRequest;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.OrderItem;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentMethod;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import com.ecommerce.backend.modules.product.entity.ProductVariant;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.ValueOperations;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("Phase 3 & 4 Upgrade Verification Tests")
class Phase3And4UpgradeTest {

    @Mock private OrderRepository orderRepository;
    @Mock private InventoryRepository inventoryRepository;
    @Mock private InventoryHistoryRepository inventoryHistoryRepository;
    @Mock private CouponRepository couponRepository;
    @Mock private CollectedCouponRepository collectedCouponRepository;
    @Mock private UserRepository userRepository;
    @Mock private OrderNotificationService orderNotificationService;
    @Mock private com.ecommerce.backend.common.service.MailService mailService;
    @Mock private PasswordEncoder passwordEncoder;
    @Mock private StringRedisTemplate redisTemplate;
    @Mock private ValueOperations<String, String> valueOperations;

    @AfterEach
    void clearSecurityContext() {
        SecurityContextHolder.clearContext();
    }

    @Test
    @DisplayName("Phase 3: OrderPaymentExpirationService auto-cancels overdue VNPAY order and restores stock + coupon")
    void expireUnpaidOrderIfOverdue_CancelsAndRestoresStockAndCoupon() {
        OrderPaymentExpirationService service = new OrderPaymentExpirationService(
                orderRepository, inventoryRepository, inventoryHistoryRepository, couponRepository, orderNotificationService);

        ProductVariant variant = ProductVariant.builder().id(10L).build();
        Order order = Order.builder()
                .id(500L)
                .paymentMethod(PaymentMethod.VNPAY)
                .paymentStatus(PaymentStatus.UNPAID)
                .orderStatus(OrderStatus.PENDING)
                .paymentDueAt(Instant.now().minus(1, ChronoUnit.MINUTES))
                .couponCode("SALE10")
                .items(List.of(OrderItem.builder().productVariant(variant).quantity(2).build()))
                .build();

        when(orderRepository.findByIdForUpdate(500L)).thenReturn(Optional.of(order));
        when(inventoryRepository.addStock(eq(10L), eq(2L), any(Instant.class))).thenReturn(1);
        StockBalanceProjection balance = mock(StockBalanceProjection.class);
        when(balance.getInventory()).thenReturn(Inventory.builder().id(1L).build());
        when(balance.getRemaining()).thenReturn(5L);
        when(inventoryRepository.findStockBalance(10L)).thenReturn(Optional.of(balance));
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> inv.getArgument(0));

        boolean expired = service.expireUnpaidOrderIfOverdue(500L);

        assertTrue(expired);
        assertEquals(OrderStatus.CANCELLED, order.getOrderStatus());
        assertEquals(OrderPaymentExpirationService.EXPIRED_REASON, order.getCancelReason());
        verify(inventoryRepository).addStock(eq(10L), eq(2L), any(Instant.class));
        verify(inventoryHistoryRepository).save(any());
        verify(couponRepository).decrementUsedCountByCode(eq("SALE10"), any(Instant.class));
        verify(orderNotificationService).enqueueGuestUpdate(order);
    }

    @Test
    @DisplayName("Phase 3 & 4: OrderAdminService blocks unpaid VNPAY processing, blocks STAFF cancel, and confirms refund")
    void orderAdminService_GuardsAndConfirmRefund() {
        OrderAdminServiceImpl adminService = new OrderAdminServiceImpl(
                orderRepository, inventoryRepository, inventoryHistoryRepository, couponRepository, mailService, orderNotificationService);

        Order unpaidVnpay = Order.builder()
                .id(600L)
                .paymentMethod(PaymentMethod.VNPAY)
                .paymentStatus(PaymentStatus.UNPAID)
                .orderStatus(OrderStatus.PENDING)
                .items(List.of())
                .build();

        when(orderRepository.findByIdForUpdate(600L)).thenReturn(Optional.of(unpaidVnpay));

        UpdateOrderStatusRequest toProcessing = new UpdateOrderStatusRequest();
        toProcessing.setNewStatus(OrderStatus.PROCESSING);
        assertThrows(BadRequestException.class, () -> adminService.updateOrderStatus(600L, toProcessing));

        // STAFF cannot cancel via updateOrderStatus
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken("staff", null, List.of(new SimpleGrantedAuthority("ROLE_STAFF"))));
        UpdateOrderStatusRequest toCancelled = new UpdateOrderStatusRequest();
        toCancelled.setNewStatus(OrderStatus.CANCELLED);
        assertThrows(AccessDeniedException.class, () -> adminService.updateOrderStatus(600L, toCancelled));

        // Confirm refund transitions PENDING_REFUND -> REFUNDED
        unpaidVnpay.setPaymentStatus(PaymentStatus.PENDING_REFUND);
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> inv.getArgument(0));

        var refunded = adminService.confirmRefund(600L);
        assertEquals(PaymentStatus.REFUNDED, refunded.getPaymentStatus());
    }

    @Test
    @DisplayName("Phase 4: CustomerCouponService marks usedByCurrentUser from non-cancelled orders")
    void customerCouponService_MarksUsedByCurrentUser() {
        CustomerCouponServiceImpl service = new CustomerCouponServiceImpl(
                couponRepository, collectedCouponRepository, userRepository, orderRepository);

        Coupon usedCoupon = Coupon.builder()
                .id(1L).code("WELCOME10").discountType(DiscountType.PERCENTAGE).discountValue(10.0)
                .isActive(true).usageLimit(100).usedCount(1).usageLimitPerUser(1).build();
        Coupon unusedCoupon = Coupon.builder()
                .id(2L).code("SUMMER20").discountType(DiscountType.PERCENTAGE).discountValue(20.0)
                .isActive(true).usageLimit(100).usedCount(1).usageLimitPerUser(1).build();

        when(orderRepository.findUsedCouponCodesByUserId(10L)).thenReturn(List.of("WELCOME10"));
        when(collectedCouponRepository.findByUserIdOrderByCollectedAtDesc(10L)).thenReturn(List.of(
                CollectedCoupon.builder().coupon(usedCoupon).collectedAt(Instant.now()).build(),
                CollectedCoupon.builder().coupon(unusedCoupon).collectedAt(Instant.now()).build()
        ));

        var results = service.getCollectedCoupons(10L);
        assertEquals(2, results.size());
        assertTrue(results.get(0).isUsedByCurrentUser());
        assertFalse(results.get(1).isUsedByCurrentUser());
    }

    @Test
    @DisplayName("Phase 4: UserServiceImpl syncs user_blocked flag in Redis on lock and unlock")
    void userService_SyncsBlockedFlagInRedis() {
        UserServiceImpl userService = new UserServiceImpl(userRepository, passwordEncoder, redisTemplate);
        User user = User.builder().id(77L).role(Role.CUSTOMER).status(UserStatus.ACTIVE).build();
        when(userRepository.findById(77L)).thenReturn(Optional.of(user));
        when(redisTemplate.opsForValue()).thenReturn(valueOperations);

        userService.changeUserStatus(77L, UserStatus.INACTIVE);
        verify(valueOperations).set("user_blocked:77", "1");

        userService.changeUserStatus(77L, UserStatus.ACTIVE);
        verify(redisTemplate).delete("user_blocked:77");
    }
}
