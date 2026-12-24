package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.CheckoutReservationConflictException;
import com.ecommerce.backend.modules.cart.entity.Cart;
import com.ecommerce.backend.modules.cart.entity.CartItem;
import com.ecommerce.backend.modules.cart.repository.CartRepository;
import com.ecommerce.backend.modules.coupon.entity.Coupon;
import com.ecommerce.backend.modules.coupon.enums.DiscountType;
import com.ecommerce.backend.modules.coupon.repository.CouponRepository;
import com.ecommerce.backend.modules.inventory.entity.Inventory;
import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.config.CheckoutReservationProperties;
import com.ecommerce.backend.modules.order.dto.request.CheckoutItem;
import com.ecommerce.backend.modules.order.dto.request.CheckoutSessionQuoteRequest;
import com.ecommerce.backend.modules.order.dto.request.CreateCheckoutSessionRequest;
import com.ecommerce.backend.modules.order.dto.response.CheckoutSessionQuoteResponse;
import com.ecommerce.backend.modules.order.dto.response.CheckoutSessionResponse;
import com.ecommerce.backend.modules.order.entity.CheckoutSession;
import com.ecommerce.backend.modules.order.entity.CheckoutSessionItem;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionSource;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionStatus;
import com.ecommerce.backend.modules.order.repository.CheckoutSessionRepository;
import com.ecommerce.backend.modules.product.entity.Product;
import com.ecommerce.backend.modules.product.entity.ProductVariant;
import com.ecommerce.backend.modules.product.enums.ProductStatus;
import com.ecommerce.backend.modules.product.repository.ProductVariantRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Spy;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.ValueOperations;
import org.springframework.security.access.AccessDeniedException;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("CheckoutSessionServiceImpl Unit & Concurrency Tests")
class CheckoutSessionServiceImplTest {

    @Mock
    private CheckoutSessionRepository checkoutSessionRepository;

    @Mock
    private CheckoutSessionReclaimService checkoutSessionReclaimService;

    @Mock
    private CartRepository cartRepository;

    @Mock
    private ProductVariantRepository productVariantRepository;

    @Mock
    private InventoryRepository inventoryRepository;

    @Mock
    private CouponRepository couponRepository;

    @Mock
    private StringRedisTemplate redisTemplate;

    @Mock
    private ValueOperations<String, String> valueOperations;

    @Spy
    private CheckoutReservationProperties properties = new CheckoutReservationProperties();

    @InjectMocks
    private CheckoutSessionServiceImpl checkoutSessionService;

    private Product product;
    private ProductVariant variant1;
    private ProductVariant variant2;

    @BeforeEach
    void setUp() {
        lenient().when(redisTemplate.opsForValue()).thenReturn(valueOperations);
        lenient().when(valueOperations.increment(anyString())).thenReturn(1L);

        product = Product.builder()
                .id(100L)
                .name("iPhone 16 Pro")
                .status(ProductStatus.ACTIVE)
                .build();

        variant1 = ProductVariant.builder()
                .id(1001L)
                .product(product)
                .sku("IP16P-256")
                .price(new BigDecimal("25000000"))
                .imageUrl("/img/ip16.jpg")
                .status(ProductStatus.ACTIVE)
                .build();

        variant2 = ProductVariant.builder()
                .id(1002L)
                .product(product)
                .sku("IP16P-512")
                .price(new BigDecimal("30000000"))
                .imageUrl("/img/ip16-512.jpg")
                .status(ProductStatus.ACTIVE)
                .build();
    }

    @Test
    @DisplayName("Scenario 1: Reserving last unit succeeds for Customer A and conflicts (409) for Customer B")
    void createOrReuseSession_LastUnitContention_FirstSucceedsSecondGetsConflict() {
        CreateCheckoutSessionRequest req = CreateCheckoutSessionRequest.builder()
                .sourceType(CheckoutSessionSource.BUY_NOW)
                .items(List.of(CheckoutItem.builder().productVariantId(1001L).quantity(1).build()))
                .build();

        when(checkoutSessionRepository.findByUserIdAndStatusForUpdate(anyLong(), eq(CheckoutSessionStatus.ACTIVE)))
                .thenReturn(List.of());
        when(productVariantRepository.findById(1001L)).thenReturn(Optional.of(variant1));
        when(checkoutSessionRepository.save(any(CheckoutSession.class))).thenAnswer(inv -> {
            CheckoutSession s = inv.getArgument(0);
            s.setId(5001L);
            return s;
        });

        // Customer A gets the last unit
        when(inventoryRepository.reserveStockIfAvailable(eq(1001L), eq(1L), any(Instant.class)))
                .thenReturn(1)
                .thenReturn(0);
        when(checkoutSessionReclaimService.reclaimExpiredForVariant(1001L)).thenReturn(0);
        when(inventoryRepository.findByProductVariantId(1001L)).thenReturn(Optional.of(
                Inventory.builder().id(1L).quantity(1L).reservedQuantity(1L).productVariant(variant1).build()
        ));

        CheckoutSessionResponse resA = checkoutSessionService.createOrReuseSession(1L, null, "127.0.0.1", req);
        assertEquals(5001L, resA.getSessionId());
        assertEquals(CheckoutSessionStatus.ACTIVE, resA.getStatus());
        assertEquals(new BigDecimal("25000000"), resA.getSubtotal());

        // Customer B gets 409 Conflict with structured issue
        CheckoutReservationConflictException conflict = assertThrows(
                CheckoutReservationConflictException.class,
                () -> checkoutSessionService.createOrReuseSession(2L, null, "127.0.0.2", req)
        );
        assertThat(conflict.getIssues()).hasSize(1);
        assertEquals(1001L, conflict.getIssues().get(0).getVariantId());
        assertEquals(0L, conflict.getIssues().get(0).getAvailable());
    }

    @Test
    @DisplayName("Concurrency: Two threads racing for the last 1 unit result in exactly 1 success and 1 conflict")
    void createOrReuseSession_ConcurrentLastUnitRace_OnlyOneWins() throws Exception {
        AtomicLong availableStock = new AtomicLong(1L);

        when(checkoutSessionRepository.findByUserIdAndStatusForUpdate(anyLong(), eq(CheckoutSessionStatus.ACTIVE)))
                .thenReturn(List.of());
        when(productVariantRepository.findById(1001L)).thenReturn(Optional.of(variant1));
        when(inventoryRepository.reserveStockIfAvailable(eq(1001L), eq(1L), any(Instant.class)))
                .thenAnswer(inv -> availableStock.getAndUpdate(v -> v > 0 ? v - 1 : v) > 0 ? 1 : 0);
        when(checkoutSessionReclaimService.reclaimExpiredForVariant(1001L)).thenReturn(0);
        when(inventoryRepository.findByProductVariantId(1001L)).thenAnswer(inv -> Optional.of(
                Inventory.builder().id(1L).quantity(1L).reservedQuantity(1L - availableStock.get()).productVariant(variant1).build()
        ));
        when(checkoutSessionRepository.save(any(CheckoutSession.class))).thenAnswer(inv -> {
            CheckoutSession s = inv.getArgument(0);
            s.setId(System.nanoTime());
            return s;
        });

        CreateCheckoutSessionRequest req = CreateCheckoutSessionRequest.builder()
                .sourceType(CheckoutSessionSource.BUY_NOW)
                .items(List.of(CheckoutItem.builder().productVariantId(1001L).quantity(1).build()))
                .build();

        CountDownLatch ready = new CountDownLatch(2);
        CountDownLatch start = new CountDownLatch(1);
        AtomicInteger successes = new AtomicInteger();
        AtomicInteger conflicts = new AtomicInteger();

        ExecutorService pool = Executors.newFixedThreadPool(2);
        try {
            Future<?> f1 = pool.submit(() -> runRace(1L, req, ready, start, successes, conflicts));
            Future<?> f2 = pool.submit(() -> runRace(2L, req, ready, start, successes, conflicts));
            ready.await();
            start.countDown();
            f1.get();
            f2.get();
        } finally {
            pool.shutdownNow();
        }

        assertEquals(1, successes.get());
        assertEquals(1, conflicts.get());
        assertEquals(0L, availableStock.get());
    }

    private void runRace(
            Long userId,
            CreateCheckoutSessionRequest req,
            CountDownLatch ready,
            CountDownLatch start,
            AtomicInteger successes,
            AtomicInteger conflicts
    ) {
        ready.countDown();
        try {
            start.await();
            checkoutSessionService.createOrReuseSession(userId, null, "127.0.0.1", req);
            successes.incrementAndGet();
        } catch (CheckoutReservationConflictException ex) {
            conflicts.incrementAndGet();
        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
        }
    }

    @Test
    @DisplayName("F5/Reload: Identical itemsFingerprint reuses active session without extending expiresAt")
    void createOrReuseSession_SameFingerprint_ReusesExistingSession() {
        Instant originalExpiry = Instant.now().plusSeconds(320);
        String fingerprint = CheckoutSessionTokens.computeFingerprint(
                CheckoutSessionSource.USER_CART, Map.of(1001L, 2));

        Cart cart = Cart.builder()
                .id(10L)
                .items(new ArrayList<>(List.of(
                        CartItem.builder().id(1L).productVariant(variant1).quantity(2).build()
                )))
                .build();

        CheckoutSession existing = CheckoutSession.builder()
                .id(777L)
                .userId(1L)
                .sourceType(CheckoutSessionSource.USER_CART)
                .status(CheckoutSessionStatus.ACTIVE)
                .itemsFingerprint(fingerprint)
                .expiresAt(originalExpiry)
                .items(List.of(CheckoutSessionItem.builder()
                        .productVariantId(1001L)
                        .quantity(2)
                        .unitPrice(new BigDecimal("25000000"))
                        .productName("iPhone 16 Pro")
                        .build()))
                .build();

        when(cartRepository.findByUserId(1L)).thenReturn(Optional.of(cart));
        when(checkoutSessionRepository.findByUserIdAndStatusForUpdate(1L, CheckoutSessionStatus.ACTIVE))
                .thenReturn(List.of(existing));

        CheckoutSessionResponse response = checkoutSessionService.createOrReuseSession(
                1L, null, "127.0.0.1",
                CreateCheckoutSessionRequest.builder().sourceType(CheckoutSessionSource.USER_CART).build()
        );

        assertEquals(777L, response.getSessionId());
        assertEquals(originalExpiry, response.getExpiresAt());
        verify(inventoryRepository, never()).reserveStockIfAvailable(anyLong(), anyLong(), any());
        verify(checkoutSessionRepository, never()).save(any());
    }

    @Test
    @DisplayName("Switching items releases previous active session and reserves new items")
    void createOrReuseSession_DifferentItems_ReleasesOldAndCreatesNew() {
        CheckoutSession oldSession = CheckoutSession.builder()
                .id(700L)
                .userId(1L)
                .sourceType(CheckoutSessionSource.BUY_NOW)
                .status(CheckoutSessionStatus.ACTIVE)
                .itemsFingerprint("old-fingerprint")
                .expiresAt(Instant.now().plusSeconds(400))
                .items(List.of(CheckoutSessionItem.builder()
                        .productVariantId(1001L)
                        .quantity(1)
                        .unitPrice(new BigDecimal("25000000"))
                        .build()))
                .build();

        when(checkoutSessionRepository.findByUserIdAndStatusForUpdate(1L, CheckoutSessionStatus.ACTIVE))
                .thenReturn(List.of(oldSession));
        when(productVariantRepository.findById(1002L)).thenReturn(Optional.of(variant2));
        when(inventoryRepository.reserveStockIfAvailable(eq(1002L), eq(1L), any(Instant.class))).thenReturn(1);
        when(checkoutSessionRepository.save(any(CheckoutSession.class))).thenAnswer(inv -> {
            CheckoutSession s = inv.getArgument(0);
            if (s.getId() == null) s.setId(701L);
            return s;
        });

        CheckoutSessionResponse response = checkoutSessionService.createOrReuseSession(
                1L, null, "127.0.0.1",
                CreateCheckoutSessionRequest.builder()
                        .sourceType(CheckoutSessionSource.BUY_NOW)
                        .items(List.of(CheckoutItem.builder().productVariantId(1002L).quantity(1).build()))
                        .build()
        );

        assertEquals(701L, response.getSessionId());
        assertEquals(CheckoutSessionStatus.RELEASED, oldSession.getStatus());
        verify(inventoryRepository).releaseReservedStock(eq(1001L), eq(1L), any(Instant.class));
        verify(inventoryRepository).reserveStockIfAvailable(eq(1002L), eq(1L), any(Instant.class));
    }

    @Test
    @DisplayName("On-Demand Reclaim: Reclaims overdue sessions and retries reservation immediately")
    void createOrReuseSession_OnDemandReclaim_SucceedsOnRetry() {
        when(checkoutSessionRepository.findByUserIdAndStatusForUpdate(2L, CheckoutSessionStatus.ACTIVE))
                .thenReturn(List.of());
        when(productVariantRepository.findById(1001L)).thenReturn(Optional.of(variant1));
        when(inventoryRepository.reserveStockIfAvailable(eq(1001L), eq(1L), any(Instant.class)))
                .thenReturn(0)
                .thenReturn(1);
        when(checkoutSessionReclaimService.reclaimExpiredForVariant(1001L)).thenReturn(1);
        when(checkoutSessionRepository.save(any(CheckoutSession.class))).thenAnswer(inv -> {
            CheckoutSession s = inv.getArgument(0);
            s.setId(801L);
            return s;
        });

        CheckoutSessionResponse response = checkoutSessionService.createOrReuseSession(
                2L, null, "127.0.0.1",
                CreateCheckoutSessionRequest.builder()
                        .sourceType(CheckoutSessionSource.BUY_NOW)
                        .items(List.of(CheckoutItem.builder().productVariantId(1001L).quantity(1).build()))
                        .build()
        );

        assertEquals(801L, response.getSessionId());
        verify(checkoutSessionReclaimService).reclaimExpiredForVariant(1001L);
        verify(inventoryRepository, times(2)).reserveStockIfAvailable(eq(1001L), eq(1L), any(Instant.class));
    }

    @Test
    @DisplayName("Guest reservation issues a random token and stores its SHA-256 hash")
    void createOrReuseSession_GuestWithoutToken_IssuesTokenAndStoresHash() {
        when(checkoutSessionRepository.findByGuestTokenHashAndStatusForUpdate(anyString(), eq(CheckoutSessionStatus.ACTIVE)))
                .thenReturn(List.of());
        when(productVariantRepository.findById(1001L)).thenReturn(Optional.of(variant1));
        when(inventoryRepository.reserveStockIfAvailable(eq(1001L), eq(1L), any(Instant.class))).thenReturn(1);
        when(checkoutSessionRepository.save(any(CheckoutSession.class))).thenAnswer(inv -> {
            CheckoutSession s = inv.getArgument(0);
            s.setId(901L);
            return s;
        });

        CheckoutSessionResponse response = checkoutSessionService.createOrReuseSession(
                null, null, "127.0.0.1",
                CreateCheckoutSessionRequest.builder()
                        .sourceType(CheckoutSessionSource.GUEST_CART)
                        .items(List.of(CheckoutItem.builder().productVariantId(1001L).quantity(1).build()))
                        .build()
        );

        assertNotNull(response.getGuestCheckoutToken());
        ArgumentCaptor<CheckoutSession> captor = ArgumentCaptor.forClass(CheckoutSession.class);
        verify(checkoutSessionRepository).save(captor.capture());
        assertEquals(
                CheckoutSessionTokens.sha256Hex(response.getGuestCheckoutToken()),
                captor.getValue().getGuestTokenHash()
        );
    }

    @Test
    @DisplayName("Quote computes coupon discount without incrementing coupon usage")
    void quoteSession_ValidCoupon_CalculatesDiscountWithoutMutatingCoupon() {
        CheckoutSession session = CheckoutSession.builder()
                .id(600L)
                .userId(1L)
                .status(CheckoutSessionStatus.ACTIVE)
                .expiresAt(Instant.now().plusSeconds(300))
                .items(List.of(CheckoutSessionItem.builder()
                        .productVariantId(1001L)
                        .quantity(1)
                        .unitPrice(new BigDecimal("1000000"))
                        .build()))
                .build();

        Coupon coupon = Coupon.builder()
                .id(10L)
                .code("SAVE10")
                .discountType(DiscountType.PERCENTAGE)
                .discountValue(10.0)
                .isActive(true)
                .startDate(Instant.now().minus(1, ChronoUnit.DAYS))
                .endDate(Instant.now().plus(1, ChronoUnit.DAYS))
                .usageLimit(50)
                .usedCount(5)
                .build();

        when(checkoutSessionRepository.findWithItemsById(600L)).thenReturn(Optional.of(session));
        when(couponRepository.findByCode("SAVE10")).thenReturn(Optional.of(coupon));

        CheckoutSessionQuoteResponse quote = checkoutSessionService.quoteSession(
                600L, 1L, null,
                CheckoutSessionQuoteRequest.builder().shippingMethod("EXPRESS").couponCode("SAVE10").build()
        );

        assertTrue(quote.getCouponValid());
        assertEquals(new BigDecimal("1000000"), quote.getSubtotal());
        assertEquals(new BigDecimal("55000"), quote.getShippingFee());
        assertEquals(new BigDecimal("100000"), quote.getDiscountAmount());
        assertEquals(new BigDecimal("955000"), quote.getTotalPrice());
        verify(couponRepository, never()).incrementUsedCountIfAvailable(anyLong(), any());
    }

    @Test
    @DisplayName("Release session frees reserved stock and rejects consumed sessions or wrong owner")
    void releaseSession_ActiveReleasedAndConsumedRejected() {
        CheckoutSession active = CheckoutSession.builder()
                .id(601L)
                .userId(1L)
                .status(CheckoutSessionStatus.ACTIVE)
                .expiresAt(Instant.now().plusSeconds(300))
                .items(List.of(CheckoutSessionItem.builder().productVariantId(1001L).quantity(2).build()))
                .build();

        when(checkoutSessionRepository.findByIdForUpdate(601L)).thenReturn(Optional.of(active));

        // Wrong user denied
        assertThrows(AccessDeniedException.class, () -> checkoutSessionService.releaseSession(601L, 999L, null));

        // Owner releases
        checkoutSessionService.releaseSession(601L, 1L, null);
        assertEquals(CheckoutSessionStatus.RELEASED, active.getStatus());
        verify(inventoryRepository).releaseReservedStock(eq(1001L), eq(2L), any(Instant.class));

        // Consumed session cannot be released
        active.setStatus(CheckoutSessionStatus.CONSUMED);
        assertThrows(BadRequestException.class, () -> checkoutSessionService.releaseSession(601L, 1L, null));
    }

    @Test
    @DisplayName("Rate limit blocks excessive new reservation attempts")
    void createOrReuseSession_RateLimitExceeded_ThrowsBadRequest() {
        when(checkoutSessionRepository.findByUserIdAndStatusForUpdate(1L, CheckoutSessionStatus.ACTIVE))
                .thenReturn(List.of());
        when(valueOperations.increment(anyString())).thenReturn(16L);

        CreateCheckoutSessionRequest req = CreateCheckoutSessionRequest.builder()
                .sourceType(CheckoutSessionSource.BUY_NOW)
                .items(List.of(CheckoutItem.builder().productVariantId(1001L).quantity(1).build()))
                .build();

        assertThrows(BadRequestException.class,
                () -> checkoutSessionService.createOrReuseSession(1L, null, "127.0.0.1", req));
        verify(inventoryRepository, never()).reserveStockIfAvailable(anyLong(), anyLong(), any());
    }
}
