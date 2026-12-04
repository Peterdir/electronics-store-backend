package com.ecommerce.backend.modules.coupon.entity;

import com.ecommerce.backend.common.utils.Tsid;
import com.ecommerce.backend.modules.auth.entity.User;
import jakarta.persistence.*;
import lombok.*;
import java.time.Instant;

@Entity
@Table(name = "collected_coupons", uniqueConstraints = @UniqueConstraint(name = "uk_collected_coupon_user", columnNames = {"user_id", "coupon_id"}))
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CollectedCoupon {
    @Id @Tsid
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "coupon_id", nullable = false)
    private Coupon coupon;

    @Column(nullable = false, updatable = false)
    private Instant collectedAt;

    @PrePersist
    void onCreate() {
        if (collectedAt == null) collectedAt = Instant.now();
    }
}
