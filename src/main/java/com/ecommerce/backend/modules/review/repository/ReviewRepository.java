package com.ecommerce.backend.modules.review.repository;

import com.ecommerce.backend.modules.review.entity.Review;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ReviewRepository extends JpaRepository<Review, Long> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT r FROM Review r WHERE r.id = :id AND r.isDeleted = false")
    Optional<Review> findActiveByIdForUpdate(@Param("id") Long id);

    boolean existsByImageUrlAndIdNot(String imageUrl, Long id);

    @EntityGraph(attributePaths = {"product", "product.productImages", "productVariant"})
    List<Review> findByUserIdAndIsDeletedFalseOrderByCreatedAtDesc(Long userId);

    @EntityGraph(attributePaths = {"user", "orderItem", "orderItem.order"})
    @Query("""
        SELECT r FROM Review r
        WHERE r.product.id = :productId AND r.isHidden = false AND r.isDeleted = false
    """)
    Page<Review> findPublicByProductId(@Param("productId") Long productId, Pageable pageable);

    // Kiểm tra User đã Review Product chưa
    boolean existsByUserIdAndOrderItemIdAndIsDeletedFalse(Long userId, Long orderItemId);

    @Query("SELECT AVG(r.rating) " +
            "FROM Review r " +
            "WHERE r.product.id = :productId AND r.isDeleted = false AND r.isHidden = false")
    Double getAverageRatingByProductId(@Param("productId") Long productId);

    @EntityGraph(attributePaths = {"user", "product"})
    @Query("""
        SELECT r FROM Review r
        WHERE r.isDeleted = false AND
        (:rating IS NULL OR r.rating = :rating) AND
        (:productName IS NULL OR LOWER(r.product.name) LIKE LOWER(CONCAT('%', :productName, '%')))
    """)
    Page<Review> findAllForAdmin(@Param("rating") Double rating, @Param("productName") String productName, Pageable pageable);
}
