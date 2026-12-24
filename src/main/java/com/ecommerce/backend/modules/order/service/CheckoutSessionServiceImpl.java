package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.CheckoutReservationConflictException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.config.CacheNames;
import com.ecommerce.backend.modules.cart.entity.Cart;
import com.ecommerce.backend.modules.cart.entity.CartItem;
import com.ecommerce.backend.modules.cart.repository.CartRepository;
import com.ecommerce.backend.modules.coupon.entity.Coupon;
import com.ecommerce.backend.modules.coupon.repository.CouponRepository;
import com.ecommerce.backend.modules.inventory.entity.Inventory;
import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.config.CheckoutReservationProperties;
import com.ecommerce.backend.modules.order.dto.request.CheckoutItem;
import com.ecommerce.backend.modules.order.dto.request.CheckoutSessionQuoteRequest;
import com.ecommerce.backend.modules.order.dto.request.CreateCheckoutSessionRequest;
import com.ecommerce.backend.modules.order.dto.response.CheckoutReservationIssueResponse;
import com.ecommerce.backend.modules.order.dto.response.CheckoutSessionItemResponse;
import com.ecommerce.backend.modules.order.dto.response.CheckoutSessionQuoteResponse;
import com.ecommerce.backend.modules.order.dto.response.CheckoutSessionResponse;
import com.ecommerce.backend.modules.order.entity.CheckoutSession;
import com.ecommerce.backend.modules.order.entity.CheckoutSessionItem;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionSource;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionStatus;
import com.ecommerce.backend.modules.order.repository.CheckoutSessionRepository;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import com.ecommerce.backend.modules.product.entity.ProductVariant;
import com.ecommerce.backend.modules.product.repository.ProductVariantRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.TreeMap;

@Slf4j
@Service
@RequiredArgsConstructor
public class CheckoutSessionServiceImpl implements CheckoutSessionService {

    private final CheckoutSessionRepository checkoutSessionRepository;
    private final CheckoutSessionReclaimService checkoutSessionReclaimService;
    private final CartRepository cartRepository;
    private final ProductVariantRepository productVariantRepository;
    private final InventoryRepository inventoryRepository;
    private final CouponRepository couponRepository;
    private final OrderRepository orderRepository;
    private final StringRedisTemplate redisTemplate;
    private final CheckoutReservationProperties properties;

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional
    public CheckoutSessionResponse createOrReuseSession(
            Long userId,
            String guestToken,
            String clientIp,
            CreateCheckoutSessionRequest request
    ) {
        Instant now = Instant.now();
        CheckoutSessionSource sourceType = resolveSourceType(userId, request);

        String issuedGuestToken = null;
        String effectiveGuestToken = guestToken;
        String guestTokenHash = null;

        if (userId == null) {
            if (!StringUtils.hasText(effectiveGuestToken)) {
                effectiveGuestToken = CheckoutSessionTokens.generateGuestToken();
                issuedGuestToken = effectiveGuestToken;
            }
            guestTokenHash = CheckoutSessionTokens.sha256Hex(effectiveGuestToken.trim());
        }

        Map<Long, Integer> requestedQuantities = resolveRequestedQuantities(userId, sourceType, request);
        if (requestedQuantities.isEmpty()) {
            throw new BadRequestException("Your cart is empty.");
        }

        String fingerprint = CheckoutSessionTokens.computeFingerprint(sourceType, requestedQuantities);

        List<CheckoutSession> existingActive = userId != null
                ? checkoutSessionRepository.findByUserIdAndStatusForUpdate(userId, CheckoutSessionStatus.ACTIVE)
                : checkoutSessionRepository.findByGuestTokenHashAndStatusForUpdate(guestTokenHash, CheckoutSessionStatus.ACTIVE);

        CheckoutSession reusable = null;
        for (CheckoutSession session : existingActive) {
            if (reusable == null
                    && session.getExpiresAt().isAfter(now)
                    && fingerprint.equals(session.getItemsFingerprint())) {
                reusable = session;
            } else {
                releaseExistingSession(session, now);
            }
        }

        if (reusable != null) {
            return toSessionResponse(reusable, now, issuedGuestToken);
        }

        enforceRateLimit(userId, guestTokenHash, clientIp);

        TreeMap<Long, Integer> sortedQuantities = new TreeMap<>(requestedQuantities);
        List<CheckoutReservationIssueResponse> issues = new ArrayList<>();
        List<CheckoutSessionItem> sessionItems = new ArrayList<>();

        for (Map.Entry<Long, Integer> entry : sortedQuantities.entrySet()) {
            Long variantId = entry.getKey();
            int qty = entry.getValue();

            Optional<ProductVariant> variantOpt = productVariantRepository.findById(variantId);
            if (variantOpt.isEmpty() || !CheckoutPricingCalculator.isVariantPurchasable(variantOpt.get())) {
                String productName = variantOpt.map(v -> v.getProduct() != null ? v.getProduct().getName() : null).orElse(null);
                issues.add(CheckoutReservationIssueResponse.builder()
                        .variantId(variantId)
                        .productName(productName)
                        .requested(qty)
                        .available(0L)
                        .message("Sản phẩm hiện không còn khả dụng để mua.")
                        .build());
                continue;
            }

            ProductVariant variant = variantOpt.get();
            int reserved = inventoryRepository.reserveStockIfAvailable(variantId, qty, now);
            if (reserved == 0) {
                int reclaimed = checkoutSessionReclaimService.reclaimExpiredForVariant(variantId);
                if (reclaimed > 0) {
                    reserved = inventoryRepository.reserveStockIfAvailable(variantId, qty, now);
                }
            }

            if (reserved == 0) {
                long available = inventoryRepository.findByProductVariantId(variantId)
                        .map(Inventory::getAvailableQuantity)
                        .orElse(0L);
                String issueMessage = available <= 0
                        ? "Sản phẩm vừa được khách khác giữ chỗ thanh toán hoặc đã hết hàng."
                        : "Chỉ còn " + available + " sản phẩm khả dụng.";
                issues.add(CheckoutReservationIssueResponse.builder()
                        .variantId(variantId)
                        .productName(variant.getProduct().getName())
                        .requested(qty)
                        .available(available)
                        .message(issueMessage)
                        .build());
                continue;
            }

            BigDecimal unitPrice = variant.getPrice() != null ? variant.getPrice() : BigDecimal.ZERO;
            sessionItems.add(CheckoutSessionItem.builder()
                    .productVariantId(variantId)
                    .quantity(qty)
                    .unitPrice(unitPrice)
                    .productName(variant.getProduct().getName())
                    .variantSku(variant.getSku())
                    .imageUrl(variant.getImageUrl())
                    .build());
        }

        if (!issues.isEmpty()) {
            throw new CheckoutReservationConflictException(
                    "Một số sản phẩm không đủ số lượng khả dụng để giữ chỗ.",
                    issues
            );
        }

        CheckoutSession newSession = CheckoutSession.builder()
                .userId(userId)
                .guestTokenHash(guestTokenHash)
                .sourceType(sourceType)
                .status(CheckoutSessionStatus.ACTIVE)
                .itemsFingerprint(fingerprint)
                .expiresAt(now.plusSeconds(properties.getReservationTtlSeconds()))
                .createdAt(now)
                .updatedAt(now)
                .build();

        for (CheckoutSessionItem item : sessionItems) {
            item.setSession(newSession);
        }
        newSession.setItems(sessionItems);

        CheckoutSession saved = checkoutSessionRepository.save(newSession);
        return toSessionResponse(saved, now, issuedGuestToken);
    }

    @Override
    @Transactional
    public CheckoutSessionResponse getSession(Long sessionId, Long userId, String guestToken) {
        CheckoutSession session = checkoutSessionRepository.findByIdForUpdate(sessionId)
                .orElseThrow(() -> new ResourceNotFoundException("Checkout session not found."));

        verifyOwnership(session, userId, guestToken);

        Instant now = Instant.now();
        if (session.getStatus() == CheckoutSessionStatus.ACTIVE && !session.getExpiresAt().isAfter(now)) {
            releaseExistingSession(session, now);
        }

        return toSessionResponse(session, now, null);
    }

    @Override
    @Transactional(readOnly = true)
    public CheckoutSessionQuoteResponse quoteSession(
            Long sessionId,
            Long userId,
            String guestToken,
            CheckoutSessionQuoteRequest request
    ) {
        CheckoutSession session = checkoutSessionRepository.findWithItemsById(sessionId)
                .orElseThrow(() -> new ResourceNotFoundException("Checkout session not found."));

        verifyOwnership(session, userId, guestToken);

        Instant now = Instant.now();
        if (session.getStatus() != CheckoutSessionStatus.ACTIVE || !session.getExpiresAt().isAfter(now)) {
            throw new BadRequestException("Checkout session has expired. Please reserve items again.");
        }

        BigDecimal subtotal = calculateSubtotal(session.getItems());
        BigDecimal shippingFee = CheckoutPricingCalculator.calculateShippingFee(
                request != null ? request.getShippingMethod() : null
        );

        String rawCouponCode = request != null && StringUtils.hasText(request.getCouponCode())
                ? request.getCouponCode().trim()
                : null;

        String appliedCode = null;
        Boolean couponValid = null;
        String couponMessage = null;
        BigDecimal discountAmount = BigDecimal.ZERO;

        if (rawCouponCode != null) {
            Optional<Coupon> couponOpt = couponRepository.findByCode(rawCouponCode);
            if (couponOpt.isEmpty()) {
                couponValid = false;
                couponMessage = "Invalid or expired voucher code.";
            } else {
                Coupon coupon = couponOpt.get();
                Optional<String> validationError = CheckoutPricingCalculator.validateCoupon(coupon, subtotal, now);
                if (validationError.isEmpty() && userId != null && orderRepository != null) {
                    int perUserLimit = coupon.getUsageLimitPerUser() != null ? coupon.getUsageLimitPerUser() : 1;
                    if (perUserLimit > 0
                            && orderRepository.countNonCancelledByUserIdAndCouponCode(userId, coupon.getCode()) >= perUserLimit) {
                        validationError = Optional.of("Bạn đã sử dụng hết số lượt cho phép của mã giảm giá này.");
                    }
                }
                if (validationError.isPresent()) {
                    couponValid = false;
                    couponMessage = validationError.get();
                } else {
                    couponValid = true;
                    appliedCode = coupon.getCode();
                    discountAmount = CheckoutPricingCalculator.calculateDiscount(coupon, subtotal);
                    couponMessage = "Voucher applied.";
                }
            }
        }

        BigDecimal totalPrice = CheckoutPricingCalculator.calculateTotalPrice(subtotal, shippingFee, discountAmount);

        return CheckoutSessionQuoteResponse.builder()
                .sessionId(session.getId())
                .subtotal(subtotal)
                .shippingFee(shippingFee)
                .couponCode(appliedCode)
                .couponValid(couponValid)
                .couponMessage(couponMessage)
                .discountAmount(discountAmount)
                .totalPrice(totalPrice)
                .expiresAt(session.getExpiresAt())
                .serverTime(now)
                .build();
    }

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional
    public void releaseSession(Long sessionId, Long userId, String guestToken) {
        CheckoutSession session = checkoutSessionRepository.findByIdForUpdate(sessionId)
                .orElseThrow(() -> new ResourceNotFoundException("Checkout session not found."));

        verifyOwnership(session, userId, guestToken);

        if (session.getStatus() == CheckoutSessionStatus.CONSUMED) {
            throw new BadRequestException("Cannot release a checkout session that has already been consumed.");
        }

        if (session.getStatus() == CheckoutSessionStatus.ACTIVE) {
            Instant now = Instant.now();
            releaseExistingSession(session, now);
        }
    }

    private CheckoutSessionSource resolveSourceType(Long userId, CreateCheckoutSessionRequest request) {
        CheckoutSessionSource requested = request != null ? request.getSourceType() : null;
        boolean hasItems = request != null && request.getItems() != null && !request.getItems().isEmpty();

        if (userId == null) {
            if (requested == CheckoutSessionSource.USER_CART) {
                throw new AccessDeniedException("Authentication is required for user cart checkout.");
            }
            return requested != null ? requested : CheckoutSessionSource.GUEST_CART;
        }

        if (requested != null) {
            if (requested == CheckoutSessionSource.GUEST_CART) {
                return hasItems ? CheckoutSessionSource.BUY_NOW : CheckoutSessionSource.USER_CART;
            }
            return requested;
        }

        return hasItems ? CheckoutSessionSource.BUY_NOW : CheckoutSessionSource.USER_CART;
    }

    private Map<Long, Integer> resolveRequestedQuantities(
            Long userId,
            CheckoutSessionSource sourceType,
            CreateCheckoutSessionRequest request
    ) {
        Map<Long, Integer> merged = new LinkedHashMap<>();

        if (sourceType == CheckoutSessionSource.USER_CART) {
            Cart cart = cartRepository.findByUserId(userId)
                    .orElseThrow(() -> new ResourceNotFoundException("Cart not found."));
            if (cart.getItems() == null || cart.getItems().isEmpty()) {
                return merged;
            }
            for (CartItem item : cart.getItems()) {
                if (item.getProductVariant() != null && item.getQuantity() != null && item.getQuantity() > 0) {
                    merged.merge(item.getProductVariant().getId(), item.getQuantity(), Integer::sum);
                }
            }
            return merged;
        }

        List<CheckoutItem> items = request != null ? request.getItems() : null;
        if (items == null || items.isEmpty()) {
            return merged;
        }
        for (CheckoutItem item : items) {
            if (item.getProductVariantId() == null || item.getQuantity() == null || item.getQuantity() <= 0) {
                throw new BadRequestException("Invalid checkout item quantity.");
            }
            merged.merge(item.getProductVariantId(), item.getQuantity(), Integer::sum);
        }
        return merged;
    }

    private void releaseExistingSession(CheckoutSession session, Instant now) {
        Map<Long, Integer> sorted = new TreeMap<>();
        for (CheckoutSessionItem item : session.getItems()) {
            sorted.merge(item.getProductVariantId(), item.getQuantity(), Integer::sum);
        }
        sorted.forEach((variantId, qty) -> inventoryRepository.releaseReservedStock(variantId, qty, now));

        CheckoutSessionStatus targetStatus = session.getExpiresAt().isAfter(now)
                ? CheckoutSessionStatus.RELEASED
                : CheckoutSessionStatus.EXPIRED;
        session.setStatus(targetStatus);
        session.setUpdatedAt(now);
        checkoutSessionRepository.save(session);
    }

    private void verifyOwnership(CheckoutSession session, Long userId, String guestToken) {
        if (session.getUserId() != null) {
            if (userId == null || !session.getUserId().equals(userId)) {
                throw new AccessDeniedException("You do not have permission to access this checkout session.");
            }
            return;
        }

        if (!StringUtils.hasText(guestToken)
                || session.getGuestTokenHash() == null
                || !session.getGuestTokenHash().equals(CheckoutSessionTokens.sha256Hex(guestToken.trim()))) {
            throw new AccessDeniedException("Invalid guest checkout token.");
        }
    }

    private void enforceRateLimit(Long userId, String guestTokenHash, String clientIp) {
        if (redisTemplate == null) {
            return;
        }
        String prefix = properties.getRateLimitKeyPrefix();
        String subjectKey = userId != null
                ? "user:" + userId
                : "guest:" + guestTokenHash;
        String ipHash = StringUtils.hasText(clientIp)
                ? CheckoutSessionTokens.sha256Hex(clientIp.trim())
                : "unknown";

        if (!allowRate(prefix + subjectKey)
                || !allowRate(prefix + "ip:" + ipHash)) {
            throw new BadRequestException("Too many checkout reservation attempts. Please wait a few minutes and try again.");
        }
    }

    private boolean allowRate(String key) {
        try {
            Long count = redisTemplate.opsForValue().increment(key);
            if (count != null && count == 1L) {
                redisTemplate.expire(key, Duration.ofSeconds(properties.getRateLimitWindowSeconds()));
            }
            return count == null || count <= properties.getRateLimitMaxSessions();
        } catch (Exception ex) {
            log.warn("Redis rate limit check failed for key {}, allowing request: {}", key, ex.getMessage());
            return true;
        }
    }

    private BigDecimal calculateSubtotal(List<CheckoutSessionItem> items) {
        BigDecimal subtotal = BigDecimal.ZERO;
        for (CheckoutSessionItem item : items) {
            BigDecimal price = item.getUnitPrice() != null ? item.getUnitPrice() : BigDecimal.ZERO;
            subtotal = subtotal.add(price.multiply(BigDecimal.valueOf(item.getQuantity())));
        }
        return subtotal;
    }

    private CheckoutSessionResponse toSessionResponse(CheckoutSession session, Instant serverTime, String issuedGuestToken) {
        List<CheckoutSessionItemResponse> itemResponses = session.getItems().stream()
                .map(item -> {
                    BigDecimal price = item.getUnitPrice() != null ? item.getUnitPrice() : BigDecimal.ZERO;
                    BigDecimal lineSubtotal = price.multiply(BigDecimal.valueOf(item.getQuantity()));
                    return CheckoutSessionItemResponse.builder()
                            .productVariantId(item.getProductVariantId())
                            .productName(item.getProductName())
                            .variantSku(item.getVariantSku())
                            .imageUrl(item.getImageUrl())
                            .unitPrice(price)
                            .quantity(item.getQuantity())
                            .subtotal(lineSubtotal)
                            .build();
                })
                .toList();

        BigDecimal subtotal = calculateSubtotal(session.getItems());

        return CheckoutSessionResponse.builder()
                .sessionId(session.getId())
                .sourceType(session.getSourceType())
                .status(session.getStatus())
                .expiresAt(session.getExpiresAt())
                .serverTime(serverTime)
                .subtotal(subtotal)
                .items(itemResponses)
                .guestCheckoutToken(issuedGuestToken)
                .build();
    }
}
