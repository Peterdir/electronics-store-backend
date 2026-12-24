package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.config.CacheNames;
import com.ecommerce.backend.modules.coupon.repository.CouponRepository;
import com.ecommerce.backend.modules.inventory.dto.internal.StockBalanceProjection;
import com.ecommerce.backend.modules.inventory.entity.InventoryHistory;
import com.ecommerce.backend.modules.inventory.enums.InventoryAction;
import com.ecommerce.backend.modules.inventory.repository.InventoryHistoryRepository;
import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.OrderItem;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentMethod;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.Instant;
import java.util.Map;
import java.util.TreeMap;

@Slf4j
@Service
@RequiredArgsConstructor
public class OrderPaymentExpirationService {

    public static final String EXPIRED_REASON = "Đơn hàng tự động hủy do quá thời gian thanh toán VNPay";

    private final OrderRepository orderRepository;
    private final InventoryRepository inventoryRepository;
    private final InventoryHistoryRepository inventoryHistoryRepository;
    private final CouponRepository couponRepository;
    private final OrderNotificationService orderNotificationService;

    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public boolean expireUnpaidOrderIfOverdue(Long orderId) {
        Order order = orderRepository.findByIdForUpdate(orderId).orElse(null);
        if (order == null) {
            return false;
        }

        Instant now = Instant.now();
        if (order.getPaymentMethod() != PaymentMethod.VNPAY
                || order.getPaymentStatus() != PaymentStatus.UNPAID
                || order.getOrderStatus() != OrderStatus.PENDING
                || order.getPaymentDueAt() == null
                || order.getPaymentDueAt().isAfter(now)) {
            return false;
        }

        restoreInventory(order, now);

        if (StringUtils.hasText(order.getCouponCode())) {
            couponRepository.decrementUsedCountByCode(order.getCouponCode().trim(), now);
        }

        order.setOrderStatus(OrderStatus.CANCELLED);
        order.setCancelReason(EXPIRED_REASON);
        order.setCancelledAt(now);
        Order saved = orderRepository.save(order);

        orderNotificationService.enqueueGuestUpdate(saved);
        log.info("Auto-cancelled overdue VNPay order #{}", orderId);
        return true;
    }

    private void restoreInventory(Order order, Instant now) {
        if (order.getItems() == null || order.getItems().isEmpty()) {
            return;
        }

        Map<Long, Integer> quantities = new TreeMap<>();
        for (OrderItem item : order.getItems()) {
            if (item != null && item.getProductVariant() != null && item.getProductVariant().getId() != null) {
                quantities.merge(item.getProductVariant().getId(), item.getQuantity(), Integer::sum);
            }
        }

        quantities.forEach((variantId, quantity) -> {
            if (inventoryRepository.addStock(variantId, quantity, now) == 1) {
                StockBalanceProjection balance = inventoryRepository.findStockBalance(variantId).orElse(null);
                if (balance != null) {
                    inventoryHistoryRepository.save(InventoryHistory.builder()
                            .inventory(balance.getInventory())
                            .action(InventoryAction.ADD)
                            .quantityChanged((long) quantity)
                            .finalStock(balance.getRemaining())
                            .reason("Restocked from expired VNPay order #" + order.getId())
                            .performedBy("System")
                            .createdAt(now)
                            .build());
                }
            }
        });
    }
}
