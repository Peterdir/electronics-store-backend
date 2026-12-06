package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.OrderEmailOutbox;
import com.ecommerce.backend.modules.order.repository.OrderEmailOutboxRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import java.time.Instant;

@Service
@RequiredArgsConstructor
public class OrderNotificationServiceImpl implements OrderNotificationService {
    private final OrderEmailOutboxRepository outbox;

    @Override
    @Transactional
    public void enqueueGuestUpdate(Order order) {
        if (order.getUser() == null && StringUtils.hasText(order.getContactEmail())) {
            enqueue(order, "STATUS");
        }
    }

    @Override
    @Transactional
    public void enqueueAccessLink(Order order) {
        enqueue(order, "ACCESS");
    }

    private void enqueue(Order order, String kind) {
        Instant now = Instant.now();
        outbox.save(OrderEmailOutbox.builder().orderId(order.getId())
                .email(order.getContactEmail().trim()).kind(kind)
                .orderStatus(order.getEffectiveOrderStatus().name())
                .paymentStatus(order.getPaymentStatus().name())
                .createdAt(now).nextAttemptAt(now).build());
    }
}
