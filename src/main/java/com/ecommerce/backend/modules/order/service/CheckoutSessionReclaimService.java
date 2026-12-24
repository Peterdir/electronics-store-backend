package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.config.CacheNames;
import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.entity.CheckoutSession;
import com.ecommerce.backend.modules.order.entity.CheckoutSessionItem;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionStatus;
import com.ecommerce.backend.modules.order.repository.CheckoutSessionRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

@Slf4j
@Service
@RequiredArgsConstructor
public class CheckoutSessionReclaimService {

    private final CheckoutSessionRepository checkoutSessionRepository;
    private final InventoryRepository inventoryRepository;

    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public boolean expireSessionIfActive(Long sessionId) {
        CheckoutSession session = checkoutSessionRepository.findByIdForUpdate(sessionId).orElse(null);
        if (session == null) {
            return false;
        }

        Instant now = Instant.now();
        if (session.getStatus() != CheckoutSessionStatus.ACTIVE || session.getExpiresAt().isAfter(now)) {
            return false;
        }

        releaseItemsInOrder(session, now);
        session.setStatus(CheckoutSessionStatus.EXPIRED);
        session.setUpdatedAt(now);
        checkoutSessionRepository.save(session);
        return true;
    }

    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public int reclaimExpiredForVariant(Long variantId) {
        Instant now = Instant.now();
        List<Long> expiredIds = checkoutSessionRepository.findExpiredSessionIdsByVariantId(
                CheckoutSessionStatus.ACTIVE, now, variantId
        );
        if (expiredIds.isEmpty()) {
            return 0;
        }

        int reclaimed = 0;
        for (Long sessionId : expiredIds) {
            CheckoutSession session = checkoutSessionRepository.findByIdForUpdate(sessionId).orElse(null);
            if (session == null
                    || session.getStatus() != CheckoutSessionStatus.ACTIVE
                    || session.getExpiresAt().isAfter(now)) {
                continue;
            }
            releaseItemsInOrder(session, now);
            session.setStatus(CheckoutSessionStatus.EXPIRED);
            session.setUpdatedAt(now);
            checkoutSessionRepository.save(session);
            reclaimed++;
        }

        if (reclaimed > 0) {
            log.info("On-demand reclaimed {} expired checkout session(s) for variant {}", reclaimed, variantId);
        }
        return reclaimed;
    }

    private void releaseItemsInOrder(CheckoutSession session, Instant now) {
        Map<Long, Integer> sortedQuantities = new TreeMap<>();
        for (CheckoutSessionItem item : session.getItems()) {
            sortedQuantities.merge(item.getProductVariantId(), item.getQuantity(), Integer::sum);
        }
        sortedQuantities.forEach((variantId, qty) -> {
            int updated = inventoryRepository.releaseReservedStock(variantId, qty, now);
            if (updated == 0) {
                log.warn("Could not release {} reserved units for variant {} from session {}", qty, variantId, session.getId());
            }
        });
    }
}
