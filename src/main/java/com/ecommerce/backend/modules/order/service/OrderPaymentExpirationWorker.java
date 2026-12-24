package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentMethod;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.List;

@Slf4j
@Component
@RequiredArgsConstructor
public class OrderPaymentExpirationWorker {

    private final OrderRepository orderRepository;
    private final OrderPaymentExpirationService orderPaymentExpirationService;

    @Scheduled(fixedDelayString = "${app.vnpay.expiration-poll-ms:60000}", initialDelay = 30000)
    public void cancelExpiredVnPayOrders() {
        List<Order> overdue = orderRepository
                .findTop50ByPaymentMethodAndPaymentStatusAndOrderStatusAndPaymentDueAtLessThanEqualOrderByPaymentDueAtAsc(
                        PaymentMethod.VNPAY,
                        PaymentStatus.UNPAID,
                        OrderStatus.PENDING,
                        Instant.now()
                );

        for (Order order : overdue) {
            try {
                orderPaymentExpirationService.expireUnpaidOrderIfOverdue(order.getId());
            } catch (Exception ex) {
                log.warn("Failed to auto-cancel overdue VNPay order {}", order.getId(), ex);
            }
        }
    }
}
