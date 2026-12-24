package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.entity.CheckoutSession;
import com.ecommerce.backend.modules.order.entity.CheckoutSessionItem;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionStatus;
import com.ecommerce.backend.modules.order.repository.CheckoutSessionRepository;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("CheckoutSessionReclaimService & CleanupWorker Tests")
class CheckoutSessionCleanupWorkerTest {

    @Mock
    private CheckoutSessionRepository checkoutSessionRepository;

    @Mock
    private InventoryRepository inventoryRepository;

    @InjectMocks
    private CheckoutSessionReclaimService reclaimService;

    @Test
    @DisplayName("expireSessionIfActive releases stock in ascending variantId order and marks EXPIRED")
    void expireSessionIfActive_OverdueActive_ReleasesInOrder() {
        CheckoutSession session = CheckoutSession.builder()
                .id(100L)
                .status(CheckoutSessionStatus.ACTIVE)
                .expiresAt(Instant.now().minusSeconds(10))
                .items(List.of(
                        CheckoutSessionItem.builder().productVariantId(20L).quantity(3).build(),
                        CheckoutSessionItem.builder().productVariantId(10L).quantity(1).build()
                ))
                .build();

        when(checkoutSessionRepository.findByIdForUpdate(100L)).thenReturn(Optional.of(session));
        when(inventoryRepository.releaseReservedStock(anyLong(), anyLong(), any(Instant.class))).thenReturn(1);

        boolean expired = reclaimService.expireSessionIfActive(100L);

        assertTrue(expired);
        assertEquals(CheckoutSessionStatus.EXPIRED, session.getStatus());

        InOrder inOrder = inOrder(inventoryRepository);
        inOrder.verify(inventoryRepository).releaseReservedStock(eq(10L), eq(1L), any(Instant.class));
        inOrder.verify(inventoryRepository).releaseReservedStock(eq(20L), eq(3L), any(Instant.class));
        verify(checkoutSessionRepository).save(session);
    }

    @Test
    @DisplayName("expireSessionIfActive ignores sessions that are not expired or already consumed")
    void expireSessionIfActive_NotExpiredOrConsumed_DoesNothing() {
        CheckoutSession activeNotExpired = CheckoutSession.builder()
                .id(101L)
                .status(CheckoutSessionStatus.ACTIVE)
                .expiresAt(Instant.now().plusSeconds(120))
                .items(List.of())
                .build();
        when(checkoutSessionRepository.findByIdForUpdate(101L)).thenReturn(Optional.of(activeNotExpired));

        assertFalse(reclaimService.expireSessionIfActive(101L));
        verifyNoInteractions(inventoryRepository);
        verify(checkoutSessionRepository, never()).save(any());
    }

    @Test
    @DisplayName("CleanupWorker processes all overdue sessions even if one fails")
    void cleanupWorker_ProcessesBatchSafely() {
        CheckoutSessionReclaimService mockReclaim = mock(CheckoutSessionReclaimService.class);
        CheckoutSessionCleanupWorker worker = new CheckoutSessionCleanupWorker(checkoutSessionRepository, mockReclaim);

        CheckoutSession s1 = CheckoutSession.builder().id(1L).build();
        CheckoutSession s2 = CheckoutSession.builder().id(2L).build();

        when(checkoutSessionRepository.findTop50ByStatusAndExpiresAtLessThanEqualOrderByExpiresAtAsc(
                eq(CheckoutSessionStatus.ACTIVE), any(Instant.class)))
                .thenReturn(List.of(s1, s2));
        when(mockReclaim.expireSessionIfActive(1L)).thenThrow(new RuntimeException("DB lock timeout"));
        when(mockReclaim.expireSessionIfActive(2L)).thenReturn(true);

        worker.expireOverdueSessions();

        verify(mockReclaim).expireSessionIfActive(1L);
        verify(mockReclaim).expireSessionIfActive(2L);
    }
}
