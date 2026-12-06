package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.modules.order.entity.*;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.repository.*;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.*;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.redis.core.*;
import org.springframework.security.access.AccessDeniedException;
import java.time.*;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;

@ExtendWith(MockitoExtension.class)
class GuestOrderAccessServiceImplTest {
    @Mock GuestOrderTokenRepository tokens;
    @Mock OrderRepository orders;
    @Mock OrderNotificationService orderNotificationService;
    @Mock StringRedisTemplate redis;
    @Mock ValueOperations<String, String> values;
    @InjectMocks GuestOrderAccessServiceImpl service;
    private final String raw = "a".repeat(43);
    private Order guest;

    private static String hash(String value) {
        try {
            return java.util.HexFormat.of().formatHex(java.security.MessageDigest.getInstance("SHA-256")
                    .digest(value.getBytes(java.nio.charset.StandardCharsets.UTF_8)));
        } catch (java.security.NoSuchAlgorithmException ex) { throw new IllegalStateException(ex); }
    }

    @BeforeEach void setup() {
        guest = Order.builder().id(42L).contactEmail("guest@example.com").build();
        lenient().when(redis.opsForValue()).thenReturn(values);
        lenient().when(values.increment(anyString())).thenReturn(1L);
    }
    GuestOrderToken token(String purpose) {
        return GuestOrderToken.builder().tokenHash(hash(raw)).orderId(42L)
                .email(guest.getContactEmail()).purpose(purpose).expiresAt(Instant.now().plusSeconds(300)).build();
    }
    @Test void issueStoresOnlyHashAndOrderScope() {
        String link = service.issueLink(guest);
        assertTrue(link.matches("[A-Za-z0-9_-]{43}"));
        ArgumentCaptor<GuestOrderToken> captor = ArgumentCaptor.forClass(GuestOrderToken.class);
        verify(tokens).save(captor.capture());
        assertEquals(hash(link), captor.getValue().getTokenHash());
        assertNotEquals(link, captor.getValue().getTokenHash());
        assertEquals(42L, captor.getValue().getOrderId());
        assertTrue(captor.getValue().getExpiresAt().isAfter(Instant.now().plusSeconds(1700)));
    }
    @Test void linkIsSingleUseAndCreatesSeparateSession() {
        var link = token("LINK");
        when(tokens.findForUpdate(hash(raw))).thenReturn(Optional.of(link));
        when(orders.findById(42L)).thenReturn(Optional.of(guest));
        var session = service.exchange(raw, "127.0.0.1");
        assertEquals(42L, session.getOrderId());
        assertNotEquals(raw, session.getToken());
        assertNotNull(link.getConsumedAt());
        assertThrows(BadRequestException.class, () -> service.exchange(raw, "127.0.0.1"));
    }
    @Test void expiredConsumedOrWrongPurposeLinksAreRejected() {
        for (String kind : List.of("expired", "used", "session")) {
            var link = token(kind.equals("session") ? "SESSION" : "LINK");
            if (kind.equals("expired")) link.setExpiresAt(Instant.now().minusSeconds(1));
            if (kind.equals("used")) link.setConsumedAt(Instant.now());
            when(tokens.findForUpdate(anyString())).thenReturn(Optional.of(link));
            assertThrows(BadRequestException.class, () -> service.exchange(raw, "127.0.0.1"));
        }
        verify(tokens, never()).save(any());
    }
    @Test void sessionCannotViewAnotherOrderOrAnAccountOrder() {
        var session = token("SESSION");
        when(tokens.findById(anyString())).thenReturn(Optional.of(session));
        assertThrows(AccessDeniedException.class, () -> service.authorize(43L, raw));
        when(orders.existsGuestOrderForEmail(42L, "guest@example.com")).thenReturn(true);
        service.authorize(42L, raw);
        when(orders.existsGuestOrderForEmail(42L, "guest@example.com")).thenReturn(false);
        assertThrows(AccessDeniedException.class, () -> service.authorize(42L, raw));
    }
    @Test void changedEmailRevokesExistingAccess() {
        var session = token("SESSION");
        when(tokens.findById(anyString())).thenReturn(Optional.of(session));
        when(orders.existsGuestOrderForEmail(42L, "guest@example.com")).thenReturn(false);
        assertThrows(AccessDeniedException.class, () -> service.authorize(42L, raw));
    }
    @Test void missingAndMalformedCredentialsNeverQueryAnOrder() {
        assertThrows(AccessDeniedException.class, () -> service.authorize(42L, null));
        assertThrows(AccessDeniedException.class, () -> service.authorize(42L, "bad"));
        assertThrows(BadRequestException.class, () -> service.exchange("bad", "127.0.0.1"));
        verifyNoInteractions(orders, tokens);
    }
    @Test void requestOnlyQueuesForMatchingGuestEmailAndHasRateLimit() {
        when(orders.findById(42L)).thenReturn(Optional.of(guest));
        service.requestLink(42L, " GUEST@example.com ", "127.0.0.1");
        verify(orderNotificationService).enqueueAccessLink(guest);
        clearInvocations(orderNotificationService);
        service.requestLink(42L, "wrong@example.com", "127.0.0.1");
        service.requestLink(43L, "guest@example.com", "127.0.0.1");
        when(values.increment(anyString())).thenReturn(100L);
        service.requestLink(42L, "guest@example.com", "127.0.0.1");
        verifyNoInteractions(orderNotificationService);
    }
    @Test void expiredSessionAndLinkUsedAsSessionAreRejected() {
        for (String purpose : List.of("LINK", "SESSION")) {
            var t = token(purpose); t.setExpiresAt(Instant.now().minusSeconds(1));
            when(tokens.findById(anyString())).thenReturn(Optional.of(t));
            assertThrows(AccessDeniedException.class, () -> service.authorize(42L, raw));
        }
    }
}
