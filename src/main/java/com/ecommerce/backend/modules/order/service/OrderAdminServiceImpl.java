package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.common.service.MailService;
import com.ecommerce.backend.config.CacheNames;
import com.ecommerce.backend.modules.coupon.repository.CouponRepository;
import com.ecommerce.backend.modules.inventory.dto.internal.StockBalanceProjection;
import com.ecommerce.backend.modules.inventory.entity.InventoryHistory;
import com.ecommerce.backend.modules.inventory.enums.InventoryAction;
import com.ecommerce.backend.modules.inventory.repository.InventoryHistoryRepository;
import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.dto.request.CancelOrderRequest;
import com.ecommerce.backend.modules.order.dto.request.UpdateOrderStatusRequest;
import com.ecommerce.backend.modules.order.dto.response.OrderDetailAdminResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderItemResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderListAdminResponse;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.OrderItem;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentMethod;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import com.ecommerce.backend.modules.product.entity.ProductVariant;
import org.springframework.transaction.annotation.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.util.StringUtils;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

@Service
@RequiredArgsConstructor
public class OrderAdminServiceImpl implements OrderAdminService {

    private final OrderRepository orderRepository;
    private final InventoryRepository inventoryRepository;
    private final InventoryHistoryRepository inventoryHistoryRepository;
    private final CouponRepository couponRepository;
    private final MailService mailService;
    private final OrderNotificationService orderNotificationService;

    @Override
    @Transactional(readOnly = true)
    public Page<OrderListAdminResponse> getOrders(String keyword, OrderStatus orderStatus, PaymentStatus paymentStatus, Pageable pageable) {
        return orderRepository.searchOrdersAdmin(keyword, orderStatus, paymentStatus, pageable)
                .map(this::mapToOrderListResponse);
    }

    @Override
    @Transactional(readOnly = true)
    public OrderDetailAdminResponse getOrderDetail(Long orderId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("This order no longer exists or its status has been changed. Data is being updated."));
        return mapToOrderDetailResponse(order);
    }

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional
    public OrderDetailAdminResponse updateOrderStatus(Long orderId, UpdateOrderStatusRequest request) {

        Order order = orderRepository.findByIdForUpdate(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("This order no longer exists or its status has been changed. Data is being updated."));

        OrderStatus currentStatus = order.getOrderStatus();
        OrderStatus newStatus = request.getNewStatus();

        if (!currentStatus.canTransitionTo(newStatus)) {
            throw new BadRequestException("Invalid status transition. Please follow the correct order flow.");
        }

        boolean isCancelled = newStatus == OrderStatus.CANCELLED;
        boolean isDelivered = newStatus == OrderStatus.DELIVERED;
        boolean isPaid = order.getPaymentStatus() == PaymentStatus.PAID;

        if (isCancelled) {
            ensureCanCancelViaStatusUpdate();
        }

        if (order.getPaymentMethod() == PaymentMethod.VNPAY
                && order.getPaymentStatus() != PaymentStatus.PAID
                && (newStatus == OrderStatus.PROCESSING
                    || newStatus == OrderStatus.SHIPPED
                    || newStatus == OrderStatus.DELIVERED)) {
            throw new BadRequestException("Cannot process or ship an unpaid VNPay order.");
        }

        if (isCancelled) {
            restoreInventory(order, "Order status updated to CANCELLED by Admin");
            restoreCouponUsage(order);
            order.setCancelReason("Cancelled by Admin via status update");
            order.setCancelledAt(Instant.now());

            if (isPaid) {
                order.setPaymentStatus(PaymentStatus.PENDING_REFUND);
            }
        }

        if (isDelivered) {
            if (order.getPaymentMethod() == PaymentMethod.COD && order.getPaymentStatus() == PaymentStatus.UNPAID) {
                order.setPaymentStatus(PaymentStatus.PAID);
            }

            if (order.getPaymentStatus() != PaymentStatus.PAID) {
                throw new BadRequestException(
                        "Cannot mark an order as delivered before payment is completed."
                );
            }
        }

        order.setOrderStatus(newStatus);
        Order updatedOrder = orderRepository.save(order);
        orderNotificationService.enqueueGuestUpdate(updatedOrder);

        if (isCancelled && order.getUser() != null && order.getUser().getEmail() != null) {
            sendCancellationEmailAfterCommit(
                    order.getUser().getEmail(),
                    order.getId(),
                    order.getCancelReason()
            );
        }

        OrderDetailAdminResponse response = mapToOrderDetailResponse(updatedOrder);
        if (isCancelled) {
            response = response.toBuilder()
                .message(isPaid
                    ? "Order cancelled. Your refund will be processed within 3-5 business days."
                    : "Order cancelled successfully.")
                .build();
        }

        return response;
    }

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional
    public OrderDetailAdminResponse cancelOrder(Long orderId, CancelOrderRequest request) {
        return cancelOrder(orderId, request, "Admin");
    }

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional
    public OrderDetailAdminResponse cancelOrder(Long orderId, CancelOrderRequest request, String actor) {
        Order order = orderRepository.findByIdForUpdate(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("This order no longer exists or its status has been changed. Data is being updated."));

        switch (order.getOrderStatus()) {
            case SHIPPED ->
                    throw new BadRequestException("This order can no longer be cancelled as it has already been shipped.");
            case DELIVERED, RETURN_REQUESTED, RETURNED, RETURN_REJECTED ->
                    throw new BadRequestException("Cannot cancel an order that has already been delivered.");
            case CANCELLED ->
                    throw new BadRequestException("This order is already cancelled.");
            default -> {}
        }

        boolean isPaid = order.getPaymentStatus() == PaymentStatus.PAID;

        restoreInventory(order, request.getReason(), actor);
        restoreCouponUsage(order);
        order.setOrderStatus(OrderStatus.CANCELLED);

        if (isPaid) {
            order.setPaymentStatus(PaymentStatus.PENDING_REFUND);
        }

        order.setCancelReason(request.getReason());
        order.setCancelledAt(Instant.now());
        Order updatedOrder = orderRepository.save(order);
        orderNotificationService.enqueueGuestUpdate(updatedOrder);

        if (order.getUser() != null && order.getUser().getEmail() != null) {
            sendCancellationEmailAfterCommit(
                    order.getUser().getEmail(),
                    order.getId(),
                    request.getReason()
            );
        }

        OrderDetailAdminResponse response = mapToOrderDetailResponse(updatedOrder);
        if (isPaid) {
            response = response.toBuilder().message("Order cancelled. Your refund will be processed within 3-5 business days.").build();
        } else {
            response = response.toBuilder().message("Order cancelled successfully.").build();
        }
        return response;
    }

    @Override
    @Transactional
    public OrderDetailAdminResponse confirmRefund(Long orderId) {
        Order order = orderRepository.findByIdForUpdate(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("This order no longer exists or its status has been changed. Data is being updated."));

        if (order.getPaymentStatus() != PaymentStatus.PENDING_REFUND) {
            throw new BadRequestException("Only orders with PENDING_REFUND payment status can be confirmed as refunded.");
        }

        order.setPaymentStatus(PaymentStatus.REFUNDED);
        Order updatedOrder = orderRepository.save(order);
        orderNotificationService.enqueueGuestUpdate(updatedOrder);

        return mapToOrderDetailResponse(updatedOrder).toBuilder()
                .message("Refund confirmed successfully.")
                .build();
    }

    private void ensureCanCancelViaStatusUpdate() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getAuthorities() == null || auth.getAuthorities().isEmpty()) {
            return;
        }
        boolean isAdminOrManager = auth.getAuthorities().stream()
                .anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()) || "ROLE_MANAGER".equals(a.getAuthority()));
        if (!isAdminOrManager) {
            throw new AccessDeniedException("Only ADMIN or MANAGER can cancel orders.");
        }
    }

    private void sendCancellationEmailAfterCommit(String email, Long orderId, String reason) {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    mailService.sendOrderCancellationEmail(email, orderId, reason);
                }
            });
        } else {
            mailService.sendOrderCancellationEmail(email, orderId, reason);
        }
    }

    private void restoreInventory(Order order, String reason) {
        restoreInventory(order, reason, "Admin");
    }

    private void restoreInventory(Order order, String reason, String actor) {
        if (order.getItems() == null || order.getItems().isEmpty()) {
            return;
        }

        Map<Long, Integer> quantities = new TreeMap<>();
        for (OrderItem item : order.getItems()) {
            if (item == null || item.getProductVariant() == null || item.getProductVariant().getId() == null) {
                throw new IllegalStateException("Order item missing product variant for order #" + order.getId());
            }
            quantities.merge(item.getProductVariant().getId(), item.getQuantity(), Integer::sum);
        }

        Instant now = Instant.now();

        quantities.forEach((variantId, quantity) -> {
            if (inventoryRepository.addStock(variantId, quantity, now) != 1) {
                throw new IllegalStateException("Missing inventory when restoring variant: " + variantId);
            }

            StockBalanceProjection balance = inventoryRepository.findStockBalance(variantId)
                    .orElseThrow(() -> new IllegalStateException("Missing inventory after restore: " + variantId));

            InventoryHistory history = InventoryHistory.builder()
                    .inventory(balance.getInventory())
                    .action(InventoryAction.ADD)
                    .quantityChanged((long) quantity)
                    .finalStock(balance.getRemaining())
                    .reason("Restocked from cancelled order #" + order.getId() + ": " + reason)
                    .performedBy(actor)
                    .createdAt(now)
                    .build();

            inventoryHistoryRepository.save(history);
        });
    }

    private void restoreCouponUsage(Order order) {
        if (!StringUtils.hasText(order.getCouponCode())) {
            return;
        }
        couponRepository.decrementUsedCountByCode(order.getCouponCode().trim(), Instant.now());
    }

    private OrderListAdminResponse mapToOrderListResponse(Order order) {
        return OrderListAdminResponse.builder()
                .id(order.getId())
                .customerName(order.getUser() != null ? order.getUser().getFullName() : order.getRecipientName())
                .customerEmail(order.getUser() != null ? order.getUser().getEmail() : order.getContactEmail())
                .totalPrice(order.getTotalPrice())
                .orderDate(order.getCreatedAt())
                .paymentStatus(order.getPaymentStatus())
                .orderStatus(order.getEffectiveOrderStatus())
                .build();
    }

    private OrderDetailAdminResponse mapToOrderDetailResponse(Order order) {
        List<OrderItemResponse> itemResponses = order.getItems().stream()
                .map(item -> OrderItemResponse.builder()
                        .id(item.getId())
                        .variantId(item.getProductVariant() != null ? item.getProductVariant().getId() : null)
                        .productName(item.getProductName())
                        .variantSku(item.getVariantSku())
                        .thumbnailUrl(item.getThumbnailUrl())
                        .unitPrice(item.getUnitPrice())
                        .quantity(item.getQuantity())
                        .subtotal(item.getSubtotal())
                        .build())
                .toList();
        return OrderDetailAdminResponse.builder()
                .id(order.getId())
                .userId(order.getUser() != null ? order.getUser().getId() : null)
                .customerName(order.getUser() != null ? order.getUser().getFullName() : null)
                .customerEmail(order.getUser() != null ? order.getUser().getEmail() : order.getContactEmail())
                .recipientName(order.getRecipientName())
                .recipientPhone(order.getRecipientPhone())
                .shippingAddress(order.getShippingAddress())
                .subtotal(order.getSubtotal())
                .shippingFee(order.getShippingFee())
                .couponCode(order.getCouponCode())
                .discountAmount(order.getDiscountAmount())
                .totalPrice(order.getTotalPrice())
                .orderStatus(order.getEffectiveOrderStatus())
                .paymentStatus(order.getPaymentStatus())
                .paymentMethod(order.getPaymentMethod())
                .cancelReason(order.getCancelReason())
                .cancelledAt(order.getCancelledAt())
                .createdAt(order.getCreatedAt())
                .updatedAt(order.getUpdatedAt())
                .items(itemResponses)
                .build();
    }
}
