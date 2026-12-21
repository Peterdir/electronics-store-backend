package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.mail.MailLinkLifetime;
import com.ecommerce.backend.modules.order.dto.internal.GuestOrderSessionGrant;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.GuestOrderToken;
import com.ecommerce.backend.modules.order.repository.GuestOrderTokenRepository;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Locale;

@Service
@RequiredArgsConstructor
public class GuestOrderAccessServiceImpl implements GuestOrderAccessService {
    private final GuestOrderTokenRepository tokens;
    private final OrderRepository orders;
    private final OrderNotificationService orderNotificationService;
    private final StringRedisTemplate redis;
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final Duration LINK_TTL = Duration.ofMinutes(MailLinkLifetime.GUEST_ORDER_MINUTES);
    private static final String INVALID_LINK = "Liên kết không hợp lệ hoặc đã hết hạn. Vui lòng yêu cầu liên kết mới.";

    private boolean allow(String key, int limit, Duration duration) {
        String redisKey = "guest-orders:" + key;

        Long count = redis.opsForValue().increment(redisKey);

        if (count != null && count == 1)
            redis.expire(redisKey, duration);

        return count != null && count <= limit;
    }

    @Override
    @Transactional
    public void requestLink(Long orderId, String email, String ip) {
        if (!allow("request:" + hash(ip), 10, Duration.ofHours(1))) return;

        if (!allow("order:" + orderId + ":"
                + hash(email.trim().toLowerCase(Locale.ROOT)), 1, Duration.ofMinutes(1))) return;

        orders.findById(orderId)
                .filter(o -> o.getUser() == null && sameEmail(o.getContactEmail(), email))
                .ifPresent(orderNotificationService::enqueueAccessLink);
    }

    @Override
    @Transactional
    public String issueLink(Order order) {
        return issue(order.getId(), order.getContactEmail(), "LINK", LINK_TTL);
    }

    @Override
    @Transactional
    public GuestOrderSessionGrant exchange(String raw, String ip) {
        if (!allow("exchange:" + hash(ip), 30, Duration.ofMinutes(15)))
            throw new BadRequestException(INVALID_LINK);

        if (raw == null || !raw.matches("[A-Za-z0-9_-]{43}"))
            throw new BadRequestException(INVALID_LINK);

        GuestOrderToken link = tokens.findForUpdate(hash(raw))
                .orElseThrow(() -> new BadRequestException(INVALID_LINK));

        if (!valid(link, "LINK"))
            throw new BadRequestException(INVALID_LINK);

        Order order = orders.findById(link.getOrderId())
                .orElseThrow(() -> new BadRequestException(INVALID_LINK));

        if (order.getUser() != null || !sameEmail(order.getContactEmail(), link.getEmail()))
            throw new BadRequestException(INVALID_LINK);

        link.setConsumedAt(Instant.now());
        tokens.save(link);

        String session = issue(
                order.getId(),
                order.getContactEmail(),
                "SESSION",
                SESSION_TTL);

        return new GuestOrderSessionGrant(order.getId(), session);
    }

    @Override
    @Transactional(readOnly = true)
    public void authorize(Long orderId, String raw) {
        if (raw == null || !raw.matches("[A-Za-z0-9_-]{43}"))
            throw denied();

        GuestOrderToken session = tokens.findById(hash(raw))
                .orElseThrow(GuestOrderAccessServiceImpl::denied);

        if (!valid(session, "SESSION") || !session.getOrderId().equals(orderId))
            throw denied();

        if (!orders.existsGuestOrderForEmail(orderId, session.getEmail().trim()))
            throw denied();
    }

    @Override
    @Transactional
    public void revoke(String raw) {
        if (raw != null && raw.matches("[A-Za-z0-9_-]{43}")) tokens.deleteById(hash(raw));
    }

    private String issue(Long id, String email, String purpose, Duration ttl) {
        byte[] bytes = new byte[32]; RANDOM.nextBytes(bytes);
        String raw = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        tokens.save(GuestOrderToken.builder().tokenHash(hash(raw)).orderId(id)
                .email(email.trim()).purpose(purpose).expiresAt(Instant.now().plus(ttl)).build());
        return raw;
    }

    private boolean valid(GuestOrderToken token, String purpose) {
        return purpose.equals(token.getPurpose()) && token.getConsumedAt() == null && token.getExpiresAt().isAfter(Instant.now());
    }

    private static boolean sameEmail(String a, String b) {
        return a != null && b != null && a.trim().equalsIgnoreCase(b.trim());
    }

    private static AccessDeniedException denied() {
        return new AccessDeniedException("Phiên xem đơn đã hết hạn hoặc không hợp lệ. Vui lòng xác thực lại qua email.");
    }

    private static String hash(String value) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException ex) { throw new IllegalStateException(ex); }
    }
}
