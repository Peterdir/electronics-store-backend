package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.common.service.MailService;
import com.ecommerce.backend.modules.auth.entity.User;
import com.ecommerce.backend.modules.coupon.repository.CouponRepository;
import com.ecommerce.backend.modules.inventory.dto.internal.StockBalanceProjection;
import com.ecommerce.backend.modules.inventory.entity.Inventory;
import com.ecommerce.backend.modules.inventory.entity.InventoryHistory;
import com.ecommerce.backend.modules.inventory.repository.InventoryHistoryRepository;
import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.dto.request.CancelOrderRequest;
import com.ecommerce.backend.modules.order.dto.request.UpdateOrderStatusRequest;
import com.ecommerce.backend.modules.order.dto.response.OrderDetailAdminResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderListAdminResponse;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.OrderItem;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentMethod;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import com.ecommerce.backend.modules.product.entity.ProductVariant;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.mockito.InOrder;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("OrderAdminServiceImpl Unit Test Suite")
class OrderAdminServiceImplTest {

    @Mock
    private OrderRepository orderRepository;

    @Mock
    private InventoryRepository inventoryRepository;

    @Mock
    private InventoryHistoryRepository inventoryHistoryRepository;

    @Mock
    private CouponRepository couponRepository;

    @Mock
    private MailService mailService;

    @Mock
    private OrderNotificationService orderNotificationService;

    @InjectMocks
    private OrderAdminServiceImpl orderAdminService;

    private User user;
    private Order order;
    private OrderItem item;
    private ProductVariant variant;
    private Inventory inventory;

    @BeforeEach
    void setUp() {
        user = User.builder()
                .id(1L)
                .email("admin_user@example.com")
                .fullName("Admin Customer")
                .build();

        variant = ProductVariant.builder()
                .id(101L)
                .sku("SKU-001")
                .price(BigDecimal.valueOf(100.0))
                .build();

        inventory = Inventory.builder()
                .id(201L)
                .quantity(10L)
                .build();

        item = OrderItem.builder()
                .id(301L)
                .productVariant(variant)
                .productName("Sample Product")
                .unitPrice(BigDecimal.valueOf(100.0))
                .quantity(2)
                .subtotal(BigDecimal.valueOf(200.0))
                .build();

        order = Order.builder()
                .id(401L)
                .user(user)
                .recipientName("Recipient")
                .recipientPhone("0123456789")
                .shippingAddress("Address")
                .subtotal(BigDecimal.valueOf(200.0))
                .totalPrice(BigDecimal.valueOf(200.0))
                .orderStatus(OrderStatus.PENDING)
                .paymentStatus(PaymentStatus.UNPAID)
                .paymentMethod(PaymentMethod.COD)
                .createdAt(Instant.now())
                .updatedAt(Instant.now())
                .items(new ArrayList<>(List.of(item)))
                .build();

        item.setOrder(order);
    }

    private void stubRestore(long variantId, long quantity, Inventory targetInventory, long remaining) {
        when(inventoryRepository.addStock(eq(variantId), eq(quantity), any(Instant.class))).thenReturn(1);
        var balance = mock(StockBalanceProjection.class);
        when(balance.getInventory()).thenReturn(targetInventory);
        when(balance.getRemaining()).thenReturn(remaining);
        when(inventoryRepository.findStockBalance(variantId)).thenReturn(Optional.of(balance));
    }

    @Nested
    @DisplayName("Admin Get Orders Tests")
    class GetOrdersTests {
        @Test
        @DisplayName("Search admin orders returns mapped page")
        void getOrders_Success() {
            Pageable pageable = PageRequest.of(0, 10);
            Page<Order> orderPage = new PageImpl<>(List.of(order), pageable, 1);
            when(orderRepository.searchOrdersAdmin("", null, null, pageable)).thenReturn(orderPage);

            Page<OrderListAdminResponse> result = orderAdminService.getOrders("", null, null, pageable);

            assertNotNull(result);
            assertEquals(1, result.getTotalElements());
            assertEquals(401L, result.getContent().get(0).getId());
        }
    }

    @Nested
    @DisplayName("Admin Get Order Detail Tests")
    class GetOrderDetailTests {
        @Test
        @DisplayName("Get order detail success")
        void getOrderDetail_Success() {
            when(orderRepository.findById(401L)).thenReturn(Optional.of(order));

            OrderDetailAdminResponse detail = orderAdminService.getOrderDetail(401L);

            assertNotNull(detail);
            assertEquals(401L, detail.getId());
            assertEquals("Admin Customer", detail.getCustomerName());
        }

        @Test
        @DisplayName("Get order detail not found throws ResourceNotFoundException")
        void getOrderDetail_NotFound() {
            when(orderRepository.findById(999L)).thenReturn(Optional.empty());

            assertThrows(ResourceNotFoundException.class, () -> orderAdminService.getOrderDetail(999L));
        }
    }

    @Nested
    @DisplayName("Admin Update Order Status Tests")
    class UpdateOrderStatusTests {
        @Test
        @DisplayName("Valid transition updates status successfully")
        void updateOrderStatus_Valid_Success() {
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            UpdateOrderStatusRequest request = UpdateOrderStatusRequest.builder()
                    .newStatus(OrderStatus.PROCESSING)
                    .build();

            OrderDetailAdminResponse response = orderAdminService.updateOrderStatus(401L, request);

            assertNotNull(response);
            assertEquals(OrderStatus.PROCESSING, response.getOrderStatus());
            assertNull(response.getMessage());
            verify(mailService, never()).sendOrderCancellationEmail(anyString(), anyLong(), anyString());
        }

        @Test
        @DisplayName("Invalid transition throws BadRequestException")
        void updateOrderStatus_Invalid_ThrowsBadRequest() {
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));

            UpdateOrderStatusRequest request = UpdateOrderStatusRequest.builder()
                    .newStatus(OrderStatus.DELIVERED) // Cannot jump from PENDING to DELIVERED
                    .build();

            assertThrows(BadRequestException.class, () -> orderAdminService.updateOrderStatus(401L, request));
        }

        @ParameterizedTest(name = "{0} with {1} can be delivered and is paid")
        @CsvSource({"COD, UNPAID", "COD, PAID", "VNPAY, PAID"})
        @DisplayName("Delivery records COD collection and preserves confirmed payments")
        void updateOrderStatus_ToDelivered_ValidPayment_Success(
                PaymentMethod paymentMethod, PaymentStatus paymentStatus) {
            order.setOrderStatus(OrderStatus.SHIPPED);
            order.setPaymentMethod(paymentMethod);
            order.setPaymentStatus(paymentStatus);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            when(orderRepository.save(any(Order.class))).thenAnswer(invocation -> {
                Order savedOrder = invocation.getArgument(0);
                assertEquals(OrderStatus.DELIVERED, savedOrder.getOrderStatus());
                assertEquals(PaymentStatus.PAID, savedOrder.getPaymentStatus());
                return savedOrder;
            });

            UpdateOrderStatusRequest request = UpdateOrderStatusRequest.builder()
                    .newStatus(OrderStatus.DELIVERED)
                    .build();

            OrderDetailAdminResponse response = orderAdminService.updateOrderStatus(401L, request);

            assertEquals(OrderStatus.DELIVERED, response.getOrderStatus());
            assertEquals(PaymentStatus.PAID, response.getPaymentStatus());
            assertEquals(paymentMethod, response.getPaymentMethod());
            verify(orderRepository).save(order);
            verify(orderNotificationService).enqueueGuestUpdate(order);
            verifyNoInteractions(inventoryRepository, inventoryHistoryRepository, mailService);
        }

        @ParameterizedTest(name = "{0} with {1} cannot be delivered")
        @CsvSource({
                "VNPAY, UNPAID",
                "COD, PENDING_REFUND",
                "COD, REFUNDED",
                "VNPAY, PENDING_REFUND",
                "VNPAY, REFUNDED"
        })
        @DisplayName("Delivery rejects unpaid VNPay and refund states without side effects")
        void updateOrderStatus_ToDelivered_InvalidPayment_ThrowsBadRequest(
                PaymentMethod paymentMethod, PaymentStatus paymentStatus) {
            order.setOrderStatus(OrderStatus.SHIPPED);
            order.setPaymentMethod(paymentMethod);
            order.setPaymentStatus(paymentStatus);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));

            UpdateOrderStatusRequest request = UpdateOrderStatusRequest.builder()
                    .newStatus(OrderStatus.DELIVERED)
                    .build();

            assertThrows(BadRequestException.class,
                    () -> orderAdminService.updateOrderStatus(401L, request));

            assertEquals(OrderStatus.SHIPPED, order.getOrderStatus());
            assertEquals(paymentStatus, order.getPaymentStatus());
            verify(orderRepository, never()).save(any(Order.class));
            verifyNoInteractions(orderNotificationService, inventoryRepository,
                    inventoryHistoryRepository, mailService);
        }

        @ParameterizedTest(name = "{0} to {1} preserves COD payment {2}")
        @CsvSource({
                "PENDING, PROCESSING, UNPAID",
                "PROCESSING, SHIPPED, UNPAID",
                "PENDING, PROCESSING, PAID",
                "PROCESSING, SHIPPED, PAID"
        })
        @DisplayName("Fulfillment before delivery does not change COD payment status")
        void updateOrderStatus_BeforeDelivery_PreservesPayment(
                OrderStatus currentStatus, OrderStatus newStatus, PaymentStatus paymentStatus) {
            order.setOrderStatus(currentStatus);
            order.setPaymentStatus(paymentStatus);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            UpdateOrderStatusRequest request = UpdateOrderStatusRequest.builder()
                    .newStatus(newStatus)
                    .build();

            OrderDetailAdminResponse response = orderAdminService.updateOrderStatus(401L, request);

            assertEquals(newStatus, response.getOrderStatus());
            assertEquals(paymentStatus, response.getPaymentStatus());
            assertEquals(paymentStatus, order.getPaymentStatus());
            verify(orderRepository).save(order);
            verify(orderNotificationService).enqueueGuestUpdate(order);
            verifyNoInteractions(inventoryRepository, inventoryHistoryRepository, mailService);
        }

        @Test
        @DisplayName("Guest COD delivery records payment and queues the guest update")
        void updateOrderStatus_ToDelivered_GuestCod_Success() {
            order.setUser(null);
            order.setContactEmail("guest@example.com");
            order.setOrderStatus(OrderStatus.SHIPPED);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            UpdateOrderStatusRequest request = UpdateOrderStatusRequest.builder()
                    .newStatus(OrderStatus.DELIVERED)
                    .build();

            OrderDetailAdminResponse response = orderAdminService.updateOrderStatus(401L, request);

            assertEquals(OrderStatus.DELIVERED, response.getOrderStatus());
            assertEquals(PaymentStatus.PAID, response.getPaymentStatus());
            assertNull(response.getUserId());
            assertEquals("guest@example.com", response.getCustomerEmail());
            verify(orderRepository).save(order);
            verify(orderNotificationService).enqueueGuestUpdate(order);
            verifyNoInteractions(mailService);
        }

        @Test
        @DisplayName("Transition to CANCELLED restores stock, sends mail, and sets cancel message")
        void updateOrderStatus_ToCancelled_RestoresStock() {
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            stubRestore(101L, 2L, inventory, 12L);
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            UpdateOrderStatusRequest request = UpdateOrderStatusRequest.builder()
                    .newStatus(OrderStatus.CANCELLED)
                    .build();

            OrderDetailAdminResponse response = orderAdminService.updateOrderStatus(401L, request);

            assertNotNull(response);
            assertEquals(OrderStatus.CANCELLED, response.getOrderStatus());
            assertEquals("Order cancelled successfully.", response.getMessage());
            verify(inventoryRepository, times(1)).addStock(eq(101L), eq(2L), any(Instant.class));
            verify(inventoryHistoryRepository, times(1)).save(any(InventoryHistory.class));
            verify(couponRepository, never()).decrementUsedCountByCode(anyString(), any(Instant.class));
            verify(mailService, times(1)).sendOrderCancellationEmail(
                    eq("admin_user@example.com"),
                    eq(401L),
                    eq("Cancelled by Admin via status update")
            );
        }

        @Test
        @DisplayName("Transition to CANCELLED for paid order sets PENDING_REFUND and refund message")
        void updateOrderStatus_ToCancelled_PaidOrder_SetsPendingRefund() {
            order.setPaymentStatus(PaymentStatus.PAID);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            stubRestore(101L, 2L, inventory, 12L);
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            UpdateOrderStatusRequest request = UpdateOrderStatusRequest.builder()
                    .newStatus(OrderStatus.CANCELLED)
                    .build();

            OrderDetailAdminResponse response = orderAdminService.updateOrderStatus(401L, request);

            assertNotNull(response);
            assertEquals(OrderStatus.CANCELLED, response.getOrderStatus());
            assertEquals(PaymentStatus.PENDING_REFUND, response.getPaymentStatus());
            assertEquals("Order cancelled. Your refund will be processed within 3-5 business days.", response.getMessage());
            verify(inventoryRepository, times(1)).addStock(eq(101L), eq(2L), any(Instant.class));
            verify(inventoryHistoryRepository, times(1)).save(any(InventoryHistory.class));
            verify(couponRepository, never()).decrementUsedCountByCode(anyString(), any(Instant.class));
            verify(mailService, times(1)).sendOrderCancellationEmail(
                    eq("admin_user@example.com"),
                    eq(401L),
                    eq("Cancelled by Admin via status update")
            );
        }

        @Test
        @DisplayName("Update order status to CANCELLED with coupon restores coupon usage")
        void updateOrderStatus_ToCancelledWithCoupon_RestoresCouponUsage() {
            order.setCouponCode("SALE15");
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            stubRestore(101L, 2L, inventory, 12L);
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            UpdateOrderStatusRequest request = UpdateOrderStatusRequest.builder()
                    .newStatus(OrderStatus.CANCELLED)
                    .build();

            orderAdminService.updateOrderStatus(401L, request);

            verify(couponRepository).decrementUsedCountByCode(eq("SALE15"), any(Instant.class));
        }
    }

    @Nested
    @DisplayName("Admin Cancel Order Tests")
    class CancelOrderTests {
        @Test
        @DisplayName("Cancel order success restores inventory and sets reason")
        void cancelOrder_Success() {
            order.setPaymentStatus(PaymentStatus.UNPAID);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            stubRestore(101L, 2L, inventory, 12L);
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            CancelOrderRequest request = CancelOrderRequest.builder()
                    .reason("Customer requested refund")
                    .build();

            OrderDetailAdminResponse response = orderAdminService.cancelOrder(401L, request);

            assertNotNull(response);
            assertEquals(OrderStatus.CANCELLED, response.getOrderStatus());
            assertEquals("Customer requested refund", response.getCancelReason());
            assertEquals("Order cancelled successfully.", response.getMessage());
            verify(inventoryRepository, times(1)).addStock(eq(101L), eq(2L), any(Instant.class));
            verify(inventoryHistoryRepository, times(1)).save(any(InventoryHistory.class));
            verify(couponRepository, never()).decrementUsedCountByCode(anyString(), any(Instant.class));
            verify(mailService, times(1)).sendOrderCancellationEmail(
                    eq("admin_user@example.com"),
                    eq(401L),
                    eq("Customer requested refund")
            );
        }

        @Test
        @DisplayName("Cancel order with coupon restores coupon usage")
        void cancelOrder_WithCoupon_RestoresCouponUsage() {
            order.setCouponCode("GIAM300K");
            order.setPaymentStatus(PaymentStatus.UNPAID);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            stubRestore(101L, 2L, inventory, 12L);
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            orderAdminService.cancelOrder(401L, CancelOrderRequest.builder().reason("Cancel with coupon").build());

            verify(couponRepository).decrementUsedCountByCode(eq("GIAM300K"), any(Instant.class));
        }

        @Test
        @DisplayName("Cancel order restores SKUs in ascending variantId order")
        void cancelOrder_MultipleItems_RestoresInAscendingVariantOrder() {
            ProductVariant variantLow = ProductVariant.builder().id(50L).sku("SKU-000").price(BigDecimal.valueOf(50.0)).build();
            Inventory inventoryLow = Inventory.builder().id(200L).quantity(5L).build();
            OrderItem itemLow = OrderItem.builder()
                    .id(302L).productVariant(variantLow).productName("Other Product")
                    .unitPrice(BigDecimal.valueOf(50.0)).quantity(1).subtotal(BigDecimal.valueOf(50.0)).build();
            itemLow.setOrder(order);
            order.setItems(new ArrayList<>(List.of(item, itemLow))); // 101L before 50L

            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            stubRestore(50L, 1L, inventoryLow, 6L);
            stubRestore(101L, 2L, inventory, 12L);
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            orderAdminService.cancelOrder(401L, CancelOrderRequest.builder().reason("Check order").build());

            InOrder inOrder = inOrder(inventoryRepository);
            inOrder.verify(inventoryRepository).addStock(eq(50L), eq(1L), any(Instant.class));
            inOrder.verify(inventoryRepository).addStock(eq(101L), eq(2L), any(Instant.class));
        }

        @Test
        @DisplayName("Cancel order with missing inventory throws IllegalStateException")
        void cancelOrder_MissingInventory_ThrowsIllegalStateException() {
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            when(inventoryRepository.addStock(eq(101L), eq(2L), any(Instant.class))).thenReturn(0);

            assertThrows(IllegalStateException.class, () ->
                    orderAdminService.cancelOrder(401L, CancelOrderRequest.builder().reason("Missing stock").build()));
            verify(orderRepository, never()).save(any(Order.class));
            verify(inventoryHistoryRepository, never()).save(any(InventoryHistory.class));
        }

        @Test
        @DisplayName("Cancel paid order sets PENDING_REFUND and refund message")
        void cancelOrder_PaidOrder_SetsPendingRefund() {
            order.setPaymentStatus(PaymentStatus.PAID);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            stubRestore(101L, 2L, inventory, 12L);
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            CancelOrderRequest request = CancelOrderRequest.builder()
                    .reason("Defective batch")
                    .build();

            OrderDetailAdminResponse response = orderAdminService.cancelOrder(401L, request);

            assertNotNull(response);
            assertEquals(OrderStatus.CANCELLED, response.getOrderStatus());
            assertEquals(PaymentStatus.PENDING_REFUND, response.getPaymentStatus());
            assertEquals("Order cancelled. Your refund will be processed within 3-5 business days.", response.getMessage());
            verify(mailService, times(1)).sendOrderCancellationEmail(
                    eq("admin_user@example.com"),
                    eq(401L),
                    eq("Defective batch")
            );
        }

        @Test
        @DisplayName("Cancel shipped order throws BadRequestException and does not send mail")
        void cancelOrder_Shipped_ThrowsException() {
            order.setOrderStatus(OrderStatus.SHIPPED);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));

            CancelOrderRequest request = CancelOrderRequest.builder()
                    .reason("Late delivery")
                    .build();

            BadRequestException ex = assertThrows(BadRequestException.class, () ->
                    orderAdminService.cancelOrder(401L, request)
            );
            assertEquals("This order can no longer be cancelled as it has already been shipped.", ex.getMessage());
            verify(mailService, never()).sendOrderCancellationEmail(anyString(), anyLong(), anyString());
        }

        @Test
        @DisplayName("Cancel order with no user email does not invoke mailService")
        void cancelOrder_NoUserEmail_DoesNotSendEmail() {
            order.setUser(null);
            when(orderRepository.findByIdForUpdate(401L)).thenReturn(Optional.of(order));
            stubRestore(101L, 2L, inventory, 12L);
            when(orderRepository.save(any(Order.class))).thenAnswer(i -> i.getArgument(0));

            CancelOrderRequest request = CancelOrderRequest.builder()
                    .reason("No email order")
                    .build();

            orderAdminService.cancelOrder(401L, request);

            verify(mailService, never()).sendOrderCancellationEmail(anyString(), anyLong(), anyString());
        }
    }
}
