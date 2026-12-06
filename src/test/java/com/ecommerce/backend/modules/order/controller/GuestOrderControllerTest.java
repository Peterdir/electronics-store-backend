package com.ecommerce.backend.modules.order.controller;

import com.ecommerce.backend.common.exception.GlobalExceptionHandler;
import com.ecommerce.backend.modules.order.service.*;
import com.ecommerce.backend.modules.order.dto.internal.GuestOrderSessionGrant;
import com.ecommerce.backend.modules.order.dto.request.CancelOrderRequest;
import com.ecommerce.backend.modules.order.dto.request.GuestOrderSessionRequest;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.*;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@ExtendWith(MockitoExtension.class)
class GuestOrderControllerTest {
    @Mock GuestOrderAccessService guestOrderAccessService;
    @Mock GuestOrderService guestOrderService;
    @InjectMocks GuestOrderController controller;

    @Test void exchangeSetsHttpOnlyScopedCookieAndNeverReturnsRawSessionInBody() {
        var request = new MockHttpServletRequest(); request.setSecure(true);
        when(guestOrderAccessService.exchange(anyString(), anyString())).thenReturn(new GuestOrderSessionGrant(42L, "session-secret"));
        var response = controller.createGuestOrderSession(new GuestOrderSessionRequest("a".repeat(43)), request);
        String cookie = response.getHeaders().getFirst("Set-Cookie");
        assertNotNull(cookie); assertTrue(cookie.contains("HttpOnly")); assertTrue(cookie.contains("Secure"));
        assertTrue(cookie.contains("SameSite=Strict")); assertTrue(cookie.contains("Path=/api/guest-orders/42"));
        assertEquals("no-store", response.getHeaders().getCacheControl());
        assertNotNull(response.getBody());
        assertEquals(42L, response.getBody().getOrderId());
    }
    @Test void missingActionHeaderRejectsCookieAuthenticatedMutations() {
        var request = new MockHttpServletRequest();
        assertThrows(AccessDeniedException.class, () -> controller.payGuestOrder(42L, request));
        assertThrows(AccessDeniedException.class, () -> controller.cancelGuestOrder(42L, new CancelOrderRequest("reason"), request));
        assertThrows(AccessDeniedException.class, () -> controller.logoutGuestOrderSession(42L, request));
        verifyNoInteractions(guestOrderAccessService, guestOrderService);
    }
    @Test void malformedRequestIsRejectedAndLookupResponseDoesNotRevealExistence() throws Exception {
        var mvc = MockMvcBuilders.standaloneSetup(controller).setControllerAdvice(new GlobalExceptionHandler()).build();
        mvc.perform(post("/api/guest-orders/access-links").contentType("application/json")
                        .content("{\"orderId\":\"42\",\"email\":\"bad\"}"))
                .andExpect(status().isBadRequest());
        verifyNoInteractions(guestOrderAccessService);
        mvc.perform(post("/api/guest-orders/access-links").contentType("application/json")
                        .content("{\"orderId\":\"42\",\"email\":\"guest@example.com\"}"))
                .andExpect(status().isOk()).andExpect(header().string("Cache-Control", "no-store"));
        verify(guestOrderAccessService).requestLink(eq(42L), eq("guest@example.com"), anyString());
    }

    @Test void sessionResponsePreservesLongIdAsStringAndExcludesSessionToken() throws Exception {
        long id = 9007199254740993L;
        when(guestOrderAccessService.exchange(anyString(), anyString())).thenReturn(new GuestOrderSessionGrant(id, "session-secret"));
        var mvc = MockMvcBuilders.standaloneSetup(controller).setControllerAdvice(new GlobalExceptionHandler()).build();
        mvc.perform(post("/api/guest-orders/session").contentType("application/json")
                        .content("{\"token\":\"" + "a".repeat(43) + "\"}"))
                .andExpect(status().isOk())
                .andExpect(content().string("{\"orderId\":\"9007199254740993\"}"))
                .andExpect(header().string("Cache-Control", "no-store"));
    }

    @Test void invalidSessionTokenAndOversizedCancellationNeverReachServices() throws Exception {
        var mvc = MockMvcBuilders.standaloneSetup(controller).setControllerAdvice(new GlobalExceptionHandler()).build();
        mvc.perform(post("/api/guest-orders/session").contentType("application/json").content("{\"token\":\"bad\"}"))
                .andExpect(status().isBadRequest());
        for (String reason : new String[] { " ", "a".repeat(201) }) {
            mvc.perform(post("/api/guest-orders/42/cancel").header("X-Guest-Order-Action", "1")
                            .contentType("application/json").content("{\"reason\":\"" + reason + "\"}"))
                    .andExpect(status().isBadRequest());
        }
        verifyNoInteractions(guestOrderAccessService, guestOrderService);
    }

    @Test void internalSessionGrantCannotSerializeTokenIntoJson() throws Exception {
        String json = new tools.jackson.databind.json.JsonMapper()
                .writeValueAsString(new GuestOrderSessionGrant(42L, "session-secret"));
        assertFalse(json.contains("session-secret"));
        assertFalse(json.contains("token"));
    }
}
