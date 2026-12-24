package com.ecommerce.backend.modules.product.repository;

import com.ecommerce.backend.modules.product.entity.Product;
import com.ecommerce.backend.modules.product.enums.ProductStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long>, JpaSpecificationExecutor<Product> {

    List<Product> findByCategoryIdAndStatus(Long categoryId, ProductStatus status);

    Boolean existsByCategoryId(Long categoryId);

    Long countByCategoryId(Long categoryId);

    @Modifying
    @Query("UPDATE Product p SET p.status = :status, p.updatedAt = :updatedAt WHERE p.id = :id")
    void updateStatus(@Param("id") Long id, @Param("status") ProductStatus status, @Param("updatedAt") Instant updatedAt);

    @Modifying
    @Query(value = """
        UPDATE products p
        SET p.average_rating = COALESCE((
            SELECT ROUND(AVG(r.rating), 2)
            FROM reviews r
            WHERE r.product_id = :productId AND r.is_deleted = false AND r.is_hidden = false
        ), 0)
        WHERE p.id = :productId
    """, nativeQuery = true)
    int recalculateAverageRating(@Param("productId") Long productId);

    @Query("SELECT p FROM Product p WHERE p.id = :id AND p.status = ProductStatus.ACTIVE")
    Optional<Product> findActiveProductById(@Param("id") Long productId);

    @EntityGraph(attributePaths = {"category", "brand", "variants", "variants.inventory"})
    Optional<Product> findByIdAndStatus(Long productId, ProductStatus status);

    List<Product> findTop5ByNameContainingIgnoreCaseAndStatus(String keyword, ProductStatus status);

    List<Product> findAllByIdIn(List<Long> productIds);

    @EntityGraph(attributePaths = {"category", "brand", "productImages"})
    Page<Product> findByNameContainingIgnoreCaseAndStatus(String keyword, ProductStatus status, Pageable pageable);
}
