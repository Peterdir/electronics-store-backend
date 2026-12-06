package com.ecommerce.backend.modules.order.controller;

import com.ecommerce.backend.modules.order.dto.request.CancelOrderRequest;
import com.ecommerce.backend.modules.order.dto.request.GuestOrderAccessLinkRequest;
import com.ecommerce.backend.modules.order.dto.request.GuestOrderSessionRequest;
import com.ecommerce.backend.modules.order.dto.response.GuestOrderSessionResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderDetailUserResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderMessageResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderPaymentResponse;
import com.ecommerce.backend.modules.order.service.*;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.*;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.annotation.*;
import java.time.Duration;
import java.util.Arrays;

@RestController
@RequestMapping("/api/guest-orders")
@RequiredArgsConstructor
public class GuestOrderController {

    private final GuestOrderAccessService guestOrderAccessService;
    private final GuestOrderService guestOrderService;
    private static final String COOKIE = "guest_order_session";

    @PostMapping("/access-links")
    public ResponseEntity<OrderMessageResponse> requestGuestOrderAccessLink(@Valid @RequestBody GuestOrderAccessLinkRequest body, HttpServletRequest request) {
        guestOrderAccessService.requestLink(body.getOrderId(), body.getEmail(), request.getRemoteAddr());
        return ResponseEntity.ok()
                .cacheControl(CacheControl.noStore())
                .header("Referrer-Policy", "no-referrer")
                .body(new OrderMessageResponse("Nếu thông tin khớp với đơn hàng, liên kết sẽ được gửi đến email của bạn. Vui lòng kiểm tra cả thư rác."));
    }

    @PostMapping("/session")
    public ResponseEntity<GuestOrderSessionResponse> createGuestOrderSession(@Valid @RequestBody GuestOrderSessionRequest body, HttpServletRequest request) {
        var grant = guestOrderAccessService.exchange(body.getToken(), request.getRemoteAddr());
        return ResponseEntity.ok()
                .cacheControl(CacheControl.noStore())
                .header("Referrer-Policy", "no-referrer")
                .header(HttpHeaders.SET_COOKIE, buildGuestOrderSessionCookie(grant.getOrderId().toString(), grant.getToken(),
                        GuestOrderAccessService.SESSION_TTL, request).toString())
                .body(new GuestOrderSessionResponse(grant.getOrderId()));
    }

    @GetMapping("/{id}")
    public ResponseEntity<OrderDetailUserResponse> getGuestOrderDetail(@PathVariable Long id, HttpServletRequest request) {
        return ResponseEntity.ok()
                .cacheControl(CacheControl.noStore())
                .header("Referrer-Policy", "no-referrer")
                .body(guestOrderService.detail(id, extractGuestOrderSessionToken(request)));
    }

    @PostMapping("/{id}/cancel")
    public ResponseEntity<OrderDetailUserResponse> cancelGuestOrder(@PathVariable Long id, @Valid @RequestBody CancelOrderRequest body,
                                                         HttpServletRequest request) {
        validateGuestOrderActionHeader(request);
        return ResponseEntity.ok()
                .cacheControl(CacheControl.noStore())
                .header("Referrer-Policy", "no-referrer")
                .body(guestOrderService.cancel(id, extractGuestOrderSessionToken(request), body.getReason()));
    }

    @PostMapping("/{id}/pay")
    public ResponseEntity<OrderPaymentResponse> payGuestOrder(@PathVariable Long id, HttpServletRequest request) {
        validateGuestOrderActionHeader(request);
        return ResponseEntity.ok()
                .cacheControl(CacheControl.noStore())
                .header("Referrer-Policy", "no-referrer")
                .body(guestOrderService.pay(id, extractGuestOrderSessionToken(request)));
    }

    @PostMapping("/{id}/logout")
    public ResponseEntity<OrderMessageResponse> logoutGuestOrderSession(@PathVariable Long id, HttpServletRequest request) {
        validateGuestOrderActionHeader(request);
        guestOrderAccessService.authorize(id, extractGuestOrderSessionToken(request));
        guestOrderAccessService.revoke(extractGuestOrderSessionToken(request));
        return ResponseEntity.ok()
                .cacheControl(CacheControl.noStore())
                .header("Referrer-Policy", "no-referrer")
                .header(HttpHeaders.SET_COOKIE, buildGuestOrderSessionCookie(id.toString(), "", Duration.ZERO, request).toString())
                .body(new OrderMessageResponse("Đã kết thúc phiên xem đơn."));
    }

    private static void validateGuestOrderActionHeader(HttpServletRequest request) {
        if (!"1".equals(request.getHeader("X-Guest-Order-Action"))) throw new AccessDeniedException("Yêu cầu không hợp lệ.");
    }
    private static String extractGuestOrderSessionToken(HttpServletRequest request) {
        return request.getCookies() == null ? null : Arrays.stream(request.getCookies())
                .filter(c -> COOKIE.equals(c.getName())).map(jakarta.servlet.http.Cookie::getValue).findFirst().orElse(null);
    }
    private static ResponseCookie buildGuestOrderSessionCookie(String id, String token, Duration age, HttpServletRequest request) {
        return ResponseCookie.from(COOKIE, token).httpOnly(true).secure(request.isSecure()).sameSite("Strict")
                .path("/api/guest-orders/" + id).maxAge(age).build();
    }
}
