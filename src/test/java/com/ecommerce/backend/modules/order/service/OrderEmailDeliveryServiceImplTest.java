package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.service.MailService;
import com.ecommerce.backend.modules.order.entity.*;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.repository.*;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.*;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.util.ReflectionTestUtils;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;

@ExtendWith(MockitoExtension.class)
class OrderEmailDeliveryServiceImplTest {
    @Mock OrderEmailOutboxRepository outbox;
    @Mock OrderRepository orders;
    @Mock GuestOrderAccessService guestOrderAccessService;
    @Mock GuestOrderTokenRepository tokens;
    @Mock MailService mailService;
    @InjectMocks OrderEmailDeliveryServiceImpl delivery;
    OrderEmailOutbox email;
    @BeforeEach void setup() {
        ReflectionTestUtils.setField(delivery, "frontendUrl", "https://store.example");
        email = OrderEmailOutbox.builder().id(1L).orderId(42L).email("guest@example.com").kind("STATUS")
                .orderStatus("PENDING").paymentStatus("UNPAID").nextAttemptAt(Instant.now().minusSeconds(1)).build();
        when(outbox.findForUpdate(1L)).thenReturn(Optional.of(email));
    }
    void withOrder() {
        Order order = Order.builder().id(42L).contactEmail("guest@example.com").totalPrice(BigDecimal.TEN).build();
        when(orders.findById(42L)).thenReturn(Optional.of(order));
        when(guestOrderAccessService.issueLink(order)).thenReturn("opaque-link");
    }
    @Test void sendsFreshLinkAndMarksDeliveredOnlyAfterMailSucceeds() {
        withOrder(); delivery.deliver(1L);
        verify(mailService).sendGuestOrderEmail(eq(email.getEmail()), anyString(), contains("https://store.example/track-order#token=opaque-link"));
        assertNotNull(email.getDeliveredAt());
        delivery.deliver(1L);
        verify(mailService, times(1)).sendGuestOrderEmail(anyString(), anyString(), anyString());
    }
    @Test void providerFailureSchedulesRetryAndKeepsMessagePending() {
        withOrder();
        doThrow(new IllegalStateException("offline")).when(mailService).sendGuestOrderEmail(anyString(), anyString(), anyString());
        delivery.deliver(1L);
        assertNull(email.getDeliveredAt()); assertEquals(1, email.getAttempts());
        assertTrue(email.getNextAttemptAt().isAfter(Instant.now()));
        delivery.deliver(1L);
        verify(mailService, times(1)).sendGuestOrderEmail(anyString(), anyString(), anyString());
    }
    @Test void oldEmailAddressCannotReceiveNewAccessAfterContactChanges() {
        when(orders.findById(42L)).thenReturn(Optional.of(Order.builder().id(42L).contactEmail("new@example.com").build()));
        delivery.deliver(1L);
        verifyNoInteractions(mailService, guestOrderAccessService);
        assertNotNull(email.getDeliveredAt());
    }
}
