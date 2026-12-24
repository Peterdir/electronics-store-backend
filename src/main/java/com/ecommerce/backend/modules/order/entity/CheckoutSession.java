package com.ecommerce.backend.modules.order.entity;

import com.ecommerce.backend.common.utils.Tsid;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionSource;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionStatus;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.*;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(
        name = "checkout_sessions",
        indexes = {
                @Index(name = "idx_checkout_session_status_expires", columnList = "status, expires_at"),
                @Index(name = "idx_checkout_session_user_status", columnList = "user_id, status"),
                @Index(name = "idx_checkout_session_guest_status", columnList = "guest_token_hash, status")
        }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CheckoutSession {

    @Id
    @Tsid
    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long id;

    @Column(name = "user_id")
    private Long userId;

    @Column(name = "guest_token_hash", length = 64)
    private String guestTokenHash;

    @Enumerated(EnumType.STRING)
    @Column(name = "source_type", nullable = false, length = 20)
    private CheckoutSessionSource sourceType;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private CheckoutSessionStatus status;

    @Column(name = "items_fingerprint", nullable = false, length = 64)
    private String itemsFingerprint;

    @Column(name = "order_id", unique = true)
    private Long orderId;

    @Column(name = "idempotency_key", length = 64)
    private String idempotencyKey;

    @Column(name = "expires_at", nullable = false)
    private Instant expiresAt;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @OneToMany(mappedBy = "session", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<CheckoutSessionItem> items = new ArrayList<>();

    @PrePersist
    protected void onCreate() {
        Instant now = Instant.now();
        if (createdAt == null) {
            createdAt = now;
        }
        if (updatedAt == null) {
            updatedAt = now;
        }
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = Instant.now();
    }
}
