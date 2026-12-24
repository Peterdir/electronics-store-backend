package com.ecommerce.backend.modules.inventory.repository;

import com.ecommerce.backend.modules.inventory.entity.Inventory;
import com.ecommerce.backend.modules.inventory.dto.internal.StockBalanceProjection;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface InventoryRepository extends JpaRepository<Inventory, Long> {

    @EntityGraph(attributePaths = {"productVariant", "productVariant.product"})
    @Query("""
            SELECT i from Inventory i
            WHERE (:keyword IS NULL OR LOWER(i.productVariant.product.name) LIKE LOWER(CONCAT('%', :keyword, '%')))
                AND (:minQuantity IS NULL OR i.quantity >= :minQuantity)
                AND (:maxQuantity IS NULL OR i.quantity <= :maxQuantity)
            """)
    List<Inventory> findByCriteria(@Param("keyword") String keyword, @Param("minQuantity") Long minQuantity,
            @Param("maxQuantity") Long maxQuantity);

    Optional<Inventory> findByProductVariantId(Long productVariantId);

    @Modifying
    @Query("""
        UPDATE Inventory i
        SET i.quantity = i.quantity - :quantity, i.updatedAt = :now
        WHERE i.productVariant.id = :variantId
          AND :quantity > 0
          AND (COALESCE(i.quantity, 0) - COALESCE(i.reservedQuantity, 0)) >= :quantity
        """)
    int deductIfAvailable(@Param("variantId") Long variantId,
                          @Param("quantity") long quantity, @Param("now") Instant now);

    @Modifying
    @Query("""
        UPDATE Inventory i
        SET i.reservedQuantity = COALESCE(i.reservedQuantity, 0) + :quantity, i.updatedAt = :now
        WHERE i.productVariant.id = :variantId
          AND :quantity > 0
          AND (COALESCE(i.quantity, 0) - COALESCE(i.reservedQuantity, 0)) >= :quantity
        """)
    int reserveStockIfAvailable(@Param("variantId") Long variantId,
                                @Param("quantity") long quantity,
                                @Param("now") Instant now);

    @Modifying
    @Query("""
        UPDATE Inventory i
        SET i.quantity = i.quantity - :quantity,
            i.reservedQuantity = COALESCE(i.reservedQuantity, 0) - :quantity,
            i.updatedAt = :now
        WHERE i.productVariant.id = :variantId
          AND :quantity > 0
          AND COALESCE(i.reservedQuantity, 0) >= :quantity
          AND COALESCE(i.quantity, 0) >= :quantity
        """)
    int consumeReservedStock(@Param("variantId") Long variantId,
                             @Param("quantity") long quantity,
                             @Param("now") Instant now);

    @Modifying
    @Query("""
        UPDATE Inventory i
        SET i.reservedQuantity = COALESCE(i.reservedQuantity, 0) - :quantity, i.updatedAt = :now
        WHERE i.productVariant.id = :variantId
          AND :quantity > 0
          AND COALESCE(i.reservedQuantity, 0) >= :quantity
        """)
    int releaseReservedStock(@Param("variantId") Long variantId,
                             @Param("quantity") long quantity,
                             @Param("now") Instant now);

    @Modifying
    @Query("""
        UPDATE Inventory i
        SET i.quantity = COALESCE(i.quantity, 0) + :quantity, i.updatedAt = :now
        WHERE i.productVariant.id = :variantId
          AND :quantity > 0
        """)
    int addStock(@Param("variantId") Long variantId,
                 @Param("quantity") long quantity,
                 @Param("now") Instant now);

    @Query("SELECT i AS inventory, i.quantity AS remaining FROM Inventory i WHERE i.productVariant.id = :variantId")
    Optional<StockBalanceProjection> findStockBalance(@Param("variantId") Long variantId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT i FROM Inventory i WHERE i.id = :id")
    Optional<Inventory> findByIdForUpdate(@Param("id") Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT i FROM Inventory i WHERE i.productVariant.id = :productVariantId")
    Optional<Inventory> findByProductVariantIdForUpdate(@Param("productVariantId") Long productVariantId);

    @Query("SELECT COUNT(i) FROM Inventory i WHERE i.quantity <= :threshold")
    Long countLowStockVariants(@Param("threshold") Long threshold);

    @EntityGraph(attributePaths = {"productVariant", "productVariant.product"})
    @Query("""
        SELECT i FROM Inventory i
        WHERE i.quantity <= :threshold
        ORDER BY i.quantity ASC
    """)
    List<Inventory> findTopLowStock(@Param("threshold") Long threshold, Pageable pageable);
}
