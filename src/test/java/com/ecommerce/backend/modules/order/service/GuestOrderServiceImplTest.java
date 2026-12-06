package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.enums.*;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.*;
import org.mockito.junit.jupiter.MockitoExtension;
import java.math.BigDecimal;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;

@ExtendWith(MockitoExtension.class)
class GuestOrderServiceImplTest {
    @Mock GuestOrderAccessService guestOrderAccessService;
    @Mock OrderRepository orders;
    @Mock OrderAdminService orderAdminService;
    @InjectMocks GuestOrderServiceImpl service;
    Order order;
    @BeforeEach void setup() {
        order = Order.builder().id(42L).contactEmail("guest@example.com").orderStatus(OrderStatus.PENDING)
                .paymentStatus(PaymentStatus.UNPAID).paymentMethod(PaymentMethod.COD).totalPrice(BigDecimal.TEN).build();
    }
    @Test void detailAlwaysAuthorizesAndReturnsServerActionFlags() {
        when(orders.findById(42L)).thenReturn(Optional.of(order));
        var detail = service.detail(42L, "session");
        verify(guestOrderAccessService).authorize(42L, "session");
        assertTrue(detail.getCanCancel()); assertTrue(detail.getCanPay());
        order.setOrderStatus(OrderStatus.SHIPPED);
        assertFalse(service.detail(42L, "session").getCanCancel());
        assertFalse(service.detail(42L, "session").getCanPay());
    }
    @Test void cannotCancelAfterShippingOrPayAnAlreadyPaidOrder() {
        when(orders.findByIdForUpdate(42L)).thenReturn(Optional.of(order));
        order.setOrderStatus(OrderStatus.SHIPPED);
        assertThrows(BadRequestException.class, () -> service.cancel(42L, "session", "Changed mind"));
        verifyNoInteractions(orderAdminService);
        when(orders.findById(42L)).thenReturn(Optional.of(order));
        order.setOrderStatus(OrderStatus.PENDING); order.setPaymentStatus(PaymentStatus.PAID);
        assertThrows(BadRequestException.class, () -> service.pay(42L, "session"));
    }
    @Test void cancellationUsesLockedOrderAndExistingRestockRefundLogic() {
        when(orders.findByIdForUpdate(42L)).thenReturn(Optional.of(order));
        when(orderAdminService.cancelOrder(eq(42L), any(), eq("Guest (email verified)"))).thenAnswer(invocation -> { order.setOrderStatus(OrderStatus.CANCELLED); return null; });
        assertEquals(OrderStatus.CANCELLED, service.cancel(42L, "session", "  Changed mind  ").getOrderStatus());
        verify(orderAdminService).cancelOrder(eq(42L), argThat(request -> "Changed mind".equals(request.getReason())), eq("Guest (email verified)"));
    }
    @Test void payReturnsOnlyTheRequestedOrderPaymentRoute() {
        when(orders.findById(42L)).thenReturn(Optional.of(order));
        var response = service.pay(42L, "session");
        assertEquals("/api/payments/vnpay/create?orderId=42", response.getPaymentUrl());
        verify(guestOrderAccessService).authorize(42L, "session");
    }
}
