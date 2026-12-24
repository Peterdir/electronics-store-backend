package com.ecommerce.backend.modules.inventory.entity;

import com.fasterxml.jackson.annotation.JsonFormat;

import com.ecommerce.backend.common.utils.Tsid;
import com.ecommerce.backend.modules.product.entity.ProductVariant;
import jakarta.persistence.*;
import lombok.*;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "inventories")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Inventory {

    @Id
    @Tsid
    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long id;

    private Long quantity;

    @Column(name = "reserved_quantity", nullable = false)
    @Builder.Default
    private Long reservedQuantity = 0L;

    private Instant updatedAt;

    public long getAvailableQuantity() {
        long physical = quantity != null ? quantity : 0L;
        long reserved = reservedQuantity != null ? reservedQuantity : 0L;
        return Math.max(0L, physical - reserved);
    }

    @PrePersist
    @PreUpdate
    private void ensureReservedNotNull() {
        if (reservedQuantity == null) {
            reservedQuantity = 0L;
        }
    }

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_variant_id", nullable = false, unique = true)
    private ProductVariant productVariant;

    @OneToMany(mappedBy = "inventory")
    @Builder.Default
    private List<InventoryHistory> inventoryHistories = new ArrayList<>();
}
