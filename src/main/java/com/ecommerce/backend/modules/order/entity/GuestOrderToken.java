package com.ecommerce.backend.modules.order.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.Instant;

@Entity
@Table(name = "guest_order_tokens", indexes = @Index(name = "idx_guest_token_expiry", columnList = "expires_at"))
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GuestOrderToken {

    @Id
    @Column(length = 64)
    private String tokenHash;

    @Column(nullable = false)
    private Long orderId;

    @Column(nullable = false, length = 254)
    private String email;

    @Column(nullable = false, length = 10)
    private String purpose;

    @Column(name = "expires_at", nullable = false)
    private Instant expiresAt;

    private Instant consumedAt;
}
