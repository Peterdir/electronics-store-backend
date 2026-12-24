package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.config.CacheNames;
import com.ecommerce.backend.modules.address.entity.Address;
import com.ecommerce.backend.modules.address.repository.AddressRepository;
import com.ecommerce.backend.modules.auth.entity.User;
import com.ecommerce.backend.modules.auth.repository.UserRepository;
import com.ecommerce.backend.modules.cart.entity.Cart;
import com.ecommerce.backend.modules.cart.entity.CartItem;
import com.ecommerce.backend.modules.cart.repository.CartRepository;
import com.ecommerce.backend.modules.coupon.entity.Coupon;
import com.ecommerce.backend.modules.coupon.repository.CouponRepository;
import com.ecommerce.backend.modules.inventory.entity.Inventory;
import com.ecommerce.backend.modules.inventory.dto.internal.StockBalanceProjection;
import com.ecommerce.backend.modules.inventory.entity.InventoryHistory;
import com.ecommerce.backend.modules.inventory.enums.InventoryAction;
import com.ecommerce.backend.modules.inventory.repository.InventoryHistoryRepository;
import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.dto.request.CheckoutItem;
import com.ecommerce.backend.modules.order.dto.request.CheckoutRequest;
import com.ecommerce.backend.modules.order.dto.response.CheckoutResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderItemResponse;
import com.ecommerce.backend.modules.order.entity.CheckoutSession;
import com.ecommerce.backend.modules.order.entity.CheckoutSessionItem;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.OrderItem;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionSource;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionStatus;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentMethod;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.order.repository.CheckoutSessionRepository;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import com.ecommerce.backend.modules.product.entity.ProductVariant;
import com.ecommerce.backend.modules.product.repository.ProductVariantRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Service
@RequiredArgsConstructor
public class CheckoutServiceImpl implements CheckoutService {

    private final UserRepository userRepository;
    private final AddressRepository addressRepository;
    private final ProductVariantRepository productVariantRepository;
    private final InventoryRepository inventoryRepository;
    private final InventoryHistoryRepository inventoryHistoryRepository;
    private final CartRepository cartRepository;
    private final CouponRepository couponRepository;
    private final OrderRepository orderRepository;
    private final OrderNotificationService orderNotificationService;
    private final CheckoutSessionRepository checkoutSessionRepository;

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional
    public CheckoutResponse placeOrder(Long userId, CheckoutRequest request) {
        return placeOrder(userId, request, request.getIdempotencyKey());
    }

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional
    public CheckoutResponse placeOrder(Long userId, CheckoutRequest request, String idempotencyKey) {
        String effectiveIdempotencyKey = resolveIdempotencyKey(idempotencyKey, request.getIdempotencyKey());

        if (request.getCheckoutSessionId() != null) {
            return placeOrderFromSession(userId, request, effectiveIdempotencyKey);
        }

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found."));

        ShippingInfo shippingInfo = resolveShippingAddress(request, userId);

        BigDecimal shippingFee = calculateShippingFee(request.getShippingMethod());

        boolean isBuyNow = request.getDirectItems() != null && !request.getDirectItems().isEmpty();

        OrderItemsResult itemsResult;

        Cart cart = null;

        if (isBuyNow) {
            itemsResult = buildOrderItemsFromDirectItems(request.getDirectItems());
        }
        else {
            cart = cartRepository.findByUserId(userId)
                    .orElseThrow(() -> new ResourceNotFoundException("Cart not found."));

            if (cart.getItems() == null || cart.getItems().isEmpty()) {
                throw new BadRequestException("Your cart is empty.");
            }

            itemsResult = buildOrderItemsFromCart(cart);
        }

        String contactEmail = StringUtils.hasText(request.getContactEmail())
                ? request.getContactEmail().trim()
                : user.getEmail();

        CouponResult couponResult = applyCouponIfPresent(
                request.getCouponCode(), itemsResult.subtotal(), userId, contactEmail);

        BigDecimal totalPrice = calculateTotalPrice(itemsResult.subtotal(), shippingFee, couponResult.discountAmount());

        Order order = buildOrder(user, shippingInfo, contactEmail, shippingFee,
                couponResult, itemsResult, totalPrice, request.getPaymentMethod());

        Order savedOrder = orderRepository.save(order);

        deductInventory(savedOrder, user.getFullName(), false);

        increaseCouponUsage(couponResult.coupon());

        if (!isBuyNow) {
            cart.getItems().clear();
            cartRepository.save(cart);
        }

        return buildResponse(savedOrder, request.getPaymentMethod(), false);
    }

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional
    public CheckoutResponse placeGuestOrder(CheckoutRequest request) {
        return placeGuestOrder(request, null, request.getIdempotencyKey());
    }

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional
    public CheckoutResponse placeGuestOrder(CheckoutRequest request, String guestCheckoutToken, String idempotencyKey) {
        String effectiveIdempotencyKey = resolveIdempotencyKey(idempotencyKey, request.getIdempotencyKey());

        if (request.getCheckoutSessionId() != null) {
            return placeGuestOrderFromSession(request, guestCheckoutToken, effectiveIdempotencyKey);
        }

        if (!StringUtils.hasText(request.getContactEmail())) {
            throw new BadRequestException("Vui lòng nhập email để nhận và theo dõi đơn hàng.");
        }

        if (request.getDirectItems() == null || request.getDirectItems().isEmpty()) {
            throw new BadRequestException("Your cart is empty.");
        }

        validateShippingFields(request);

        if (request.getAddressId() != null) {
            throw new AccessDeniedException("Address book is only available for registered users.");
        }

        ShippingInfo shippingInfo = new ShippingInfo(
                request.getRecipientName(),
                request.getRecipientPhone(),
                request.getShippingAddress()
        );

        BigDecimal shippingFee = calculateShippingFee(request.getShippingMethod());

        OrderItemsResult itemsResult = buildOrderItemsFromDirectItems(request.getDirectItems());

        String contactEmail = StringUtils.hasText(request.getContactEmail())
                ? request.getContactEmail().trim()
                : null;

        CouponResult couponResult = applyCouponIfPresent(
                request.getCouponCode(), itemsResult.subtotal(), null, contactEmail);

        BigDecimal totalPrice = calculateTotalPrice(itemsResult.subtotal(), shippingFee, couponResult.discountAmount());

        Order order = buildOrder(null, shippingInfo, contactEmail, shippingFee,
                couponResult, itemsResult, totalPrice, request.getPaymentMethod());

        Order savedOrder = orderRepository.save(order);

        deductInventory(savedOrder, "Guest: " + shippingInfo.recipientName(), false);

        increaseCouponUsage(couponResult.coupon());

        orderNotificationService.enqueueGuestUpdate(savedOrder);
        return buildResponse(savedOrder, request.getPaymentMethod(), true);
    }

    private CheckoutResponse placeOrderFromSession(Long userId, CheckoutRequest request, String idempotencyKey) {
        CheckoutSession session = checkoutSessionRepository.findByIdForUpdate(request.getCheckoutSessionId())
                .orElseThrow(() -> new ResourceNotFoundException("Checkout session not found."));

        if (session.getUserId() == null || !session.getUserId().equals(userId)) {
            throw new AccessDeniedException("You do not have permission to use this checkout session.");
        }

        CheckoutResponse replayed = tryReplayConsumedSession(session, idempotencyKey);
        if (replayed != null) {
            return replayed;
        }

        Instant now = Instant.now();
        ensureSessionActiveAndNotExpired(session, now);

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found."));

        ShippingInfo shippingInfo = resolveShippingAddress(request, userId);
        BigDecimal shippingFee = calculateShippingFee(request.getShippingMethod());
        OrderItemsResult itemsResult = buildOrderItemsFromSession(session);
        String contactEmail = StringUtils.hasText(request.getContactEmail())
                ? request.getContactEmail().trim()
                : user.getEmail();

        CouponResult couponResult = applyCouponIfPresent(
                request.getCouponCode(), itemsResult.subtotal(), userId, contactEmail);
        BigDecimal totalPrice = calculateTotalPrice(itemsResult.subtotal(), shippingFee, couponResult.discountAmount());

        Order order = buildOrder(user, shippingInfo, contactEmail, shippingFee,
                couponResult, itemsResult, totalPrice, request.getPaymentMethod());

        Order savedOrder = orderRepository.save(order);

        deductInventory(savedOrder, user.getFullName(), true);
        increaseCouponUsage(couponResult.coupon());

        session.setStatus(CheckoutSessionStatus.CONSUMED);
        session.setOrderId(savedOrder.getId());
        session.setIdempotencyKey(idempotencyKey);
        session.setUpdatedAt(now);
        checkoutSessionRepository.save(session);

        if (session.getSourceType() == CheckoutSessionSource.USER_CART) {
            cartRepository.findByUserId(userId).ifPresent(cart -> {
                if (cart.getItems() != null && !cart.getItems().isEmpty()) {
                    cart.getItems().clear();
                    cartRepository.save(cart);
                }
            });
        }

        return buildResponse(savedOrder, request.getPaymentMethod(), false);
    }

    private CheckoutResponse placeGuestOrderFromSession(
            CheckoutRequest request,
            String guestCheckoutToken,
            String idempotencyKey
    ) {
        CheckoutSession session = checkoutSessionRepository.findByIdForUpdate(request.getCheckoutSessionId())
                .orElseThrow(() -> new ResourceNotFoundException("Checkout session not found."));

        if (session.getUserId() != null
                || !StringUtils.hasText(guestCheckoutToken)
                || session.getGuestTokenHash() == null
                || !session.getGuestTokenHash().equals(CheckoutSessionTokens.sha256Hex(guestCheckoutToken.trim()))) {
            throw new AccessDeniedException("Invalid guest checkout token.");
        }

        CheckoutResponse replayed = tryReplayConsumedSession(session, idempotencyKey);
        if (replayed != null) {
            return replayed;
        }

        Instant now = Instant.now();
        ensureSessionActiveAndNotExpired(session, now);

        if (!StringUtils.hasText(request.getContactEmail())) {
            throw new BadRequestException("Vui lòng nhập email để nhận và theo dõi đơn hàng.");
        }
        validateShippingFields(request);
        if (request.getAddressId() != null) {
            throw new AccessDeniedException("Address book is only available for registered users.");
        }

        ShippingInfo shippingInfo = new ShippingInfo(
                request.getRecipientName(),
                request.getRecipientPhone(),
                request.getShippingAddress()
        );
        BigDecimal shippingFee = calculateShippingFee(request.getShippingMethod());
        OrderItemsResult itemsResult = buildOrderItemsFromSession(session);
        String contactEmail = request.getContactEmail().trim();

        CouponResult couponResult = applyCouponIfPresent(
                request.getCouponCode(), itemsResult.subtotal(), null, contactEmail);
        BigDecimal totalPrice = calculateTotalPrice(itemsResult.subtotal(), shippingFee, couponResult.discountAmount());

        Order order = buildOrder(null, shippingInfo, contactEmail, shippingFee,
                couponResult, itemsResult, totalPrice, request.getPaymentMethod());

        Order savedOrder = orderRepository.save(order);

        deductInventory(savedOrder, "Guest: " + shippingInfo.recipientName(), true);
        increaseCouponUsage(couponResult.coupon());

        session.setStatus(CheckoutSessionStatus.CONSUMED);
        session.setOrderId(savedOrder.getId());
        session.setIdempotencyKey(idempotencyKey);
        session.setUpdatedAt(now);
        checkoutSessionRepository.save(session);

        orderNotificationService.enqueueGuestUpdate(savedOrder);
        return buildResponse(savedOrder, request.getPaymentMethod(), true);
    }

    private CheckoutResponse tryReplayConsumedSession(CheckoutSession session, String idempotencyKey) {
        if (session.getStatus() != CheckoutSessionStatus.CONSUMED) {
            return null;
        }
        if (session.getOrderId() != null
                && StringUtils.hasText(idempotencyKey)
                && idempotencyKey.equals(session.getIdempotencyKey())) {
            Order existingOrder = orderRepository.findById(session.getOrderId())
                    .orElseThrow(() -> new ResourceNotFoundException("Order not found for consumed checkout session."));
            return buildResponse(existingOrder, existingOrder.getPaymentMethod(), existingOrder.getUser() == null);
        }
        throw new BadRequestException("This checkout session has already been used.");
    }

    private void ensureSessionActiveAndNotExpired(CheckoutSession session, Instant now) {
        if (session.getStatus() != CheckoutSessionStatus.ACTIVE || !session.getExpiresAt().isAfter(now)) {
            throw new BadRequestException("Checkout session has expired. Please reserve items again.");
        }
    }

    private String resolveIdempotencyKey(String headerKey, String bodyKey) {
        if (StringUtils.hasText(headerKey)) {
            return headerKey.trim();
        }
        if (StringUtils.hasText(bodyKey)) {
            return bodyKey.trim();
        }
        return null;
    }

    private OrderItemsResult buildOrderItemsFromSession(CheckoutSession session) {
        if (session.getItems() == null || session.getItems().isEmpty()) {
            throw new BadRequestException("Your cart is empty.");
        }

        BigDecimal subtotal = BigDecimal.ZERO;
        List<OrderItem> orderItems = new ArrayList<>();

        for (CheckoutSessionItem sessionItem : session.getItems()) {
            ProductVariant productVariant = productVariantRepository.findById(sessionItem.getProductVariantId())
                    .orElseThrow(() -> new ResourceNotFoundException("Some items are out of stock. Please update your cart."));

            if (!CheckoutPricingCalculator.isVariantPurchasable(productVariant)) {
                throw new BadRequestException("Some items are out of stock. Please update your cart.");
            }

            BigDecimal unitPrice = sessionItem.getUnitPrice() != null ? sessionItem.getUnitPrice() : BigDecimal.ZERO;
            BigDecimal itemSubtotal = unitPrice.multiply(BigDecimal.valueOf(sessionItem.getQuantity()));
            subtotal = subtotal.add(itemSubtotal);

            orderItems.add(OrderItem.builder()
                    .productVariant(productVariant)
                    .productName(sessionItem.getProductName() != null
                            ? sessionItem.getProductName()
                            : productVariant.getProduct().getName())
                    .variantSku(sessionItem.getVariantSku() != null
                            ? sessionItem.getVariantSku()
                            : productVariant.getSku())
                    .thumbnailUrl(sessionItem.getImageUrl() != null
                            ? sessionItem.getImageUrl()
                            : productVariant.getImageUrl())
                    .unitPrice(unitPrice)
                    .quantity(sessionItem.getQuantity())
                    .subtotal(itemSubtotal)
                    .build());
        }

        return new OrderItemsResult(orderItems, subtotal);
    }


    private record ShippingInfo(
            String recipientName, String recipientPhone, String shippingAddress
    ){}

    private record OrderItemsResult(
            List<OrderItem> items, BigDecimal subtotal) {}

    private record CouponResult(
            Coupon coupon, String code, BigDecimal discountAmount) {}


    private ShippingInfo resolveShippingAddress(CheckoutRequest request, Long userId) {
        if (request.getAddressId() != null) {
            Address address = addressRepository.findById(request.getAddressId())
                    .orElseThrow(() -> new ResourceNotFoundException("Address not found."));

            if (!address.getUser().getId().equals(userId)) {
                throw new AccessDeniedException("You don't have permission to use this address.");
            }

            return new ShippingInfo(
                    address.getFullName(),
                    address.getPhone(),
                    buildFullAddress(address)
            );
        }

        validateShippingFields(request);
        return new ShippingInfo(
                request.getRecipientName(),
                request.getRecipientPhone(),
                request.getShippingAddress()
        );
    }

    private String buildFullAddress(Address address) {
        return Stream.of(
                address.getSpecificAddress(),
                address.getWard(),
                address.getDistrict(),
                address.getProvince()
        ).filter(StringUtils::hasText)
                .collect(Collectors.joining(", "));
    }

    private void validateShippingFields(CheckoutRequest request) {
        if (!StringUtils.hasText(request.getRecipientName())) {
            throw new BadRequestException("Recipient name is required.");
        }

        if (!StringUtils.hasText(request.getRecipientPhone())) {
            throw new BadRequestException("Phone number is required.");
        }

        if (!StringUtils.hasText(request.getShippingAddress())) {
            throw new BadRequestException("Shipping address is required.");
        }
    }

    private BigDecimal calculateShippingFee(String shippingMethod) {
        return CheckoutPricingCalculator.calculateShippingFee(shippingMethod);
    }

    private OrderItemsResult buildOrderItemsFromDirectItems(List<CheckoutItem> items) {
        BigDecimal subtotal = BigDecimal.ZERO;
        List<OrderItem> orderItems = new ArrayList<>();

        // Gộp các dòng trùng variant để kiểm tra tồn kho theo tổng số lượng
        Map<Long, Integer> mergedItems = new LinkedHashMap<>();
        for (CheckoutItem item : items) {
            mergedItems.merge(item.getProductVariantId(), item.getQuantity(), Integer::sum);
        }

        for (Map.Entry<Long, Integer> entry : mergedItems.entrySet()) {
            Long variantId = entry.getKey();
            int quantity = entry.getValue();

            ProductVariant productVariant = productVariantRepository.findById(variantId)
                    .orElseThrow(() -> new ResourceNotFoundException("Some items are out of stock. Please update your cart."));

            if (!CheckoutPricingCalculator.isVariantPurchasable(productVariant)) {
                throw new BadRequestException("Some items are out of stock. Please update your cart.");
            }

            Inventory inventory = inventoryRepository.findByProductVariantId(variantId)
                    .orElseThrow(() -> new BadRequestException("Some items are out of stock. Please update your cart."));
            long currentStock = inventory.getAvailableQuantity();
            if (quantity > currentStock) {
                throw new BadRequestException("Some items are out of stock. Please update your cart.");
            }

            BigDecimal unitPrice = productVariant.getPrice() != null ? productVariant.getPrice() : BigDecimal.ZERO;
            BigDecimal itemSubtotal = unitPrice.multiply(BigDecimal.valueOf(quantity));

            subtotal = subtotal.add(itemSubtotal);

            orderItems.add(OrderItem.builder()
                            .productVariant(productVariant)
                            .productName(productVariant.getProduct().getName())
                            .variantSku(productVariant.getSku())
                            .thumbnailUrl(productVariant.getImageUrl())
                            .unitPrice(unitPrice)
                            .quantity(quantity)
                            .subtotal(itemSubtotal)
                    .build());
        }

        return new OrderItemsResult(orderItems, subtotal);
    }

    private OrderItemsResult buildOrderItemsFromCart(Cart cart) {
        BigDecimal subtotal = BigDecimal.ZERO;
        List<OrderItem> orderItems = new ArrayList<>();

        for (CartItem item : cart.getItems()) {
            ProductVariant productVariant = item.getProductVariant();

            if (!CheckoutPricingCalculator.isVariantPurchasable(productVariant)) {
                throw new BadRequestException("Some items are out of stock. Please update your cart.");
            }

            Inventory inventory = inventoryRepository.findByProductVariantId(productVariant.getId())
                    .orElseThrow(() -> new ResourceNotFoundException("Some items are out of stock. Please update your cart."));
            long currentStock = inventory.getAvailableQuantity();
            if (item.getQuantity() > currentStock) {
                throw new BadRequestException("Some items are out of stock. Please update your cart.");
            }

            BigDecimal unitPrice = productVariant.getPrice() != null ? productVariant.getPrice() : BigDecimal.ZERO;
            BigDecimal itemSubtotal = unitPrice.multiply(BigDecimal.valueOf(item.getQuantity()));

            subtotal = subtotal.add(itemSubtotal);

            orderItems.add(OrderItem.builder()
                    .productVariant(productVariant)
                    .productName(productVariant.getProduct().getName())
                    .variantSku(productVariant.getSku())
                    .thumbnailUrl(productVariant.getImageUrl())
                    .unitPrice(unitPrice)
                    .quantity(item.getQuantity())
                    .subtotal(itemSubtotal)
                    .build());
        }

        return new OrderItemsResult(orderItems, subtotal);
    }

    private CouponResult applyCouponIfPresent(String couponCode, BigDecimal subtotal, Long userId, String contactEmail) {
        if (!StringUtils.hasText(couponCode)) {
            return new CouponResult(null, null, BigDecimal.ZERO);
        }

        Coupon coupon = couponRepository.findByCode(couponCode.trim())
                .orElseThrow(() -> new ResourceNotFoundException("Invalid or expired voucher code."));

        CheckoutPricingCalculator.validateCoupon(coupon, subtotal, Instant.now())
                .ifPresent(error -> {
                    throw new BadRequestException(error);
                });

        int perUserLimit = coupon.getUsageLimitPerUser() != null ? coupon.getUsageLimitPerUser() : 1;
        if (perUserLimit > 0) {
            long usedByCustomer = 0L;
            if (userId != null) {
                usedByCustomer = orderRepository.countNonCancelledByUserIdAndCouponCode(userId, coupon.getCode());
            } else if (StringUtils.hasText(contactEmail)) {
                usedByCustomer = orderRepository.countNonCancelledByContactEmailAndCouponCode(contactEmail.trim(), coupon.getCode());
            }
            if (usedByCustomer >= perUserLimit) {
                throw new BadRequestException("Bạn đã sử dụng hết số lượt cho phép của mã giảm giá này.");
            }
        }

        BigDecimal discount = CheckoutPricingCalculator.calculateDiscount(coupon, subtotal);
        return new CouponResult(coupon, coupon.getCode(), discount);
    }

    private BigDecimal calculateTotalPrice(BigDecimal subtotal, BigDecimal shippingFee, BigDecimal discount) {
        return CheckoutPricingCalculator.calculateTotalPrice(subtotal, shippingFee, discount);
    }

    private Order buildOrder(
            User user,
            ShippingInfo shippingInfo,
            String contactEmail,
            BigDecimal shippingFee,
            CouponResult couponResult,
            OrderItemsResult itemsResult,
            BigDecimal totalPrice,
            PaymentMethod paymentMethod
    ) {
        Instant paymentDueAt = paymentMethod == PaymentMethod.VNPAY
                ? Instant.now().plus(15, java.time.temporal.ChronoUnit.MINUTES)
                : null;

        Order order = Order.builder()
                .user(user)
                .recipientName(shippingInfo.recipientName())
                .recipientPhone(shippingInfo.recipientPhone())
                .shippingAddress(shippingInfo.shippingAddress())
                .contactEmail(contactEmail)
                .subtotal(itemsResult.subtotal())
                .shippingFee(shippingFee)
                .couponCode(couponResult.code())
                .discountAmount(couponResult.discountAmount())
                .totalPrice(totalPrice)
                .orderStatus(OrderStatus.PENDING)
                .paymentStatus(PaymentStatus.UNPAID)
                .paymentMethod(paymentMethod)
                .paymentDueAt(paymentDueAt)
                .build();

        for (OrderItem item : itemsResult.items()) {
            item.setOrder(order);
        }

        order.setItems(new ArrayList<>(itemsResult.items()));

        return order;
    }

    private void deductInventory(Order order, String customerName, boolean consumeReserved) {
        Map<Long, Integer> quantities = new TreeMap<>();
        for (OrderItem orderItem : order.getItems()) {
            quantities.merge(orderItem.getProductVariant().getId(), orderItem.getQuantity(), Integer::sum);
        }

        quantities.forEach((variantId, quantity) ->
                deductSingleItem(variantId, order.getId(), quantity, customerName, consumeReserved));
    }

    private void deductSingleItem(Long variantId, Long orderId, int quantity, String customerName, boolean consumeReserved) {
        Instant now = Instant.now();
        int updated = consumeReserved
                ? inventoryRepository.consumeReservedStock(variantId, quantity, now)
                : inventoryRepository.deductIfAvailable(variantId, quantity, now);
        if (updated != 1) {
            throw new BadRequestException("Some items are out of stock. Please update your cart.");
        }

        StockBalanceProjection balance = inventoryRepository.findStockBalance(variantId)
                .orElseThrow(() -> new IllegalStateException("Missing inventory after deduction: " + variantId));

        inventoryHistoryRepository.save(InventoryHistory.builder()
                .inventory(balance.getInventory())
                .action(InventoryAction.DEDUCT)
                .quantityChanged((long) quantity)
                .finalStock(balance.getRemaining())
                .performedBy(customerName)
                .reason("Deducted for order #: " + orderId)
                .createdAt(now)
                .build());
    }

    private void increaseCouponUsage(Coupon coupon) {
        if (coupon == null) return;

        int updated = couponRepository.incrementUsedCountIfAvailable(coupon.getId(), Instant.now());
        if (updated == 0) {
            throw new BadRequestException("This voucher is no longer available or has reached its usage limit.");
        }
    }

    private CheckoutResponse buildResponse(Order order, PaymentMethod paymentMethod, boolean isGuest) {

        List<OrderItemResponse> itemResponses = order.getItems().stream()
                .map(item -> OrderItemResponse.builder()
                        .id(item.getId())
                        .variantId(item.getProductVariant() != null
                                ? item.getProductVariant().getId() : null)
                        .productName(item.getProductName())
                        .variantSku(item.getVariantSku())
                        .thumbnailUrl(item.getThumbnailUrl())
                        .unitPrice(item.getUnitPrice())
                        .quantity(item.getQuantity())
                        .subtotal(item.getSubtotal())
                        .build())
                .toList();

        String message;
        String paymentUrl = null;

        if (paymentMethod == PaymentMethod.COD) {
            message = "Order placed successfully!";
        } else {
            message = "Order created. Redirecting to payment gateway...";
            paymentUrl = "/api/payments/vnpay/create?orderId=" + order.getId();
        }

        return CheckoutResponse.builder()
                .orderId(order.getId())
                .recipientName(order.getRecipientName())
                .recipientPhone(order.getRecipientPhone())
                .shippingAddress(order.getShippingAddress())
                .subtotal(order.getSubtotal())
                .shippingFee(order.getShippingFee())
                .couponCode(order.getCouponCode())
                .discountAmount(order.getDiscountAmount())
                .totalPrice(order.getTotalPrice())
                .orderStatus(order.getOrderStatus())
                .paymentStatus(order.getPaymentStatus())
                .paymentMethod(order.getPaymentMethod())
                .createdAt(order.getCreatedAt())
                .items(itemResponses)
                .message(message)
                .paymentUrl(paymentUrl)
                .isGuestOrder(isGuest)
                .build();
    }
}
