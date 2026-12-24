package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.order.entity.CheckoutSession;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionStatus;
import com.ecommerce.backend.modules.order.repository.CheckoutSessionRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.List;

@Slf4j
@Component
@RequiredArgsConstructor
public class CheckoutSessionCleanupWorker {

    private final CheckoutSessionRepository checkoutSessionRepository;
    private final CheckoutSessionReclaimService checkoutSessionReclaimService;

    @Scheduled(fixedDelayString = "${app.checkout.cleanup-poll-ms:15000}", initialDelay = 15000)
    public void expireOverdueSessions() {
        List<CheckoutSession> overdue = checkoutSessionRepository
                .findTop50ByStatusAndExpiresAtLessThanEqualOrderByExpiresAtAsc(
                        CheckoutSessionStatus.ACTIVE,
                        Instant.now()
                );

        for (CheckoutSession session : overdue) {
            try {
                checkoutSessionReclaimService.expireSessionIfActive(session.getId());
            } catch (Exception ex) {
                log.warn("Failed to expire overdue checkout session {}", session.getId(), ex);
            }
        }
    }
}
