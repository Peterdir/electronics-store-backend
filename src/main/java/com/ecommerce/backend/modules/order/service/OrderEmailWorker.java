package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.order.repository.OrderEmailOutboxRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.*;
import org.springframework.stereotype.Component;
import java.time.Instant;

@Component @RequiredArgsConstructor @Slf4j
public class OrderEmailWorker {
    private final OrderEmailOutboxRepository outbox;
    private final OrderEmailDeliveryService orderEmailDeliveryService;

    @Scheduled(fixedDelayString = "${app.guest-orders.mail-poll-ms:30000}", initialDelay = 10000)
    public void sendPending() {
        for (var email : outbox.findTop20ByDeliveredAtIsNullAndAttemptsLessThanAndNextAttemptAtLessThanEqualOrderByCreatedAtAsc(10, Instant.now())) {
            try { orderEmailDeliveryService.deliver(email.getId()); }
            catch (Exception ex) { log.warn("Could not process guest order email {}", email.getId()); }
        }
    }
    @Scheduled(fixedDelay = 86400000, initialDelay = 60000)
    public void cleanup() { orderEmailDeliveryService.cleanExpired(); }

    @Configuration @EnableScheduling
    static class SchedulingConfiguration {}
}
