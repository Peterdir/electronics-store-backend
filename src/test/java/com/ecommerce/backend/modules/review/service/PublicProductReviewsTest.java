package com.ecommerce.backend.modules.review.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.common.service.FileStorageService;
import com.ecommerce.backend.modules.auth.entity.User;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.OrderItem;
import com.ecommerce.backend.modules.order.repository.OrderItemRepository;
import com.ecommerce.backend.modules.product.entity.Product;
import com.ecommerce.backend.modules.product.repository.ProductRepository;
import com.ecommerce.backend.modules.review.entity.Review;
import com.ecommerce.backend.modules.review.repository.ReviewRepository;
import org.junit.jupiter.api.Test;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class PublicProductReviewsTest {
    private final ReviewRepository reviews = mock(ReviewRepository.class);
    private final ProductRepository products = mock(ProductRepository.class);
    private final ReviewServiceImpl service = new ReviewServiceImpl(reviews, products,
            mock(FileStorageService.class), mock(OrderItemRepository.class));

    @Test
    void pagesPublicReviewsWithStableOrderAndReply() {
        when(products.findActiveProductById(12L)).thenReturn(Optional.of(Product.builder().id(12L).build()));
        Review review = Review.builder().id(9007199254740993L)
                .user(User.builder().fullName("  Nguyễn Văn A  ").build())
                .rating(4.5)
                .reviewText("Good").imageUrl("/uploads/reviews/test.png")
                .adminReply("Thank you").createdAt(Instant.parse("2026-12-02T00:00:00Z")).build();
        when(reviews.findPublicByProductId(eq(12L), any(Pageable.class))).thenAnswer(call -> {
            Pageable page = call.getArgument(1);
            assertEquals(1, page.getPageNumber());
            assertEquals(Sort.by(Sort.Order.desc("createdAt"), Sort.Order.desc("id")), page.getSort());
            return new PageImpl<>(List.of(review), page, 11);
        });
        when(reviews.getAverageRatingByProductId(12L)).thenReturn(4.5);
        var result = service.getProductReviews(12L, 1, 10);
        assertEquals(11, result.page().totalElements());
        assertEquals(2, result.page().totalPages());
        assertEquals(9007199254740993L, result.content().getFirst().id());
        assertEquals("Nguyễn Văn A", result.content().getFirst().customerName());
        assertEquals("Thank you", result.content().getFirst().adminReply());
        assertEquals(4.5, result.averageRating());
    }

    @Test
    void emptyPublicReviewsHaveZeroAverage() {
        when(products.findActiveProductById(12L)).thenReturn(Optional.of(Product.builder().id(12L).build()));
        when(reviews.findPublicByProductId(eq(12L), any(Pageable.class))).thenAnswer(call ->
                new PageImpl<>(List.of(), call.getArgument(1), 0));
        var result = service.getProductReviews(12L, 0, 10);
        assertTrue(result.content().isEmpty());
        assertEquals(0, result.page().totalElements());
        assertEquals(0, result.averageRating());
    }

    @Test
    void fallsBackToOrderRecipientOrMaskedEmailWhenFullNameIsBlank() {
        when(products.findActiveProductById(12L)).thenReturn(Optional.of(Product.builder().id(12L).build()));
        Review fromOrder = Review.builder().id(1L).rating(5.0)
                .user(User.builder().fullName("   ").email("buyer@example.com").build())
                .orderItem(OrderItem.builder()
                        .order(Order.builder().recipientName("  Trần Thị B  ").build())
                        .build())
                .build();
        Review fromEmail = Review.builder().id(2L).rating(4.0)
                .user(User.builder().email("nguyenvana@gmail.com").build())
                .build();
        when(reviews.findPublicByProductId(eq(12L), any(Pageable.class)))
                .thenReturn(new PageImpl<>(List.of(fromOrder, fromEmail)));
        when(reviews.getAverageRatingByProductId(12L)).thenReturn(4.5);

        var result = service.getProductReviews(12L, 0, 10);
        assertEquals("Trần Thị B", result.content().get(0).customerName());
        assertEquals("ngu***", result.content().get(1).customerName());
    }

    @Test
    void unavailableProductsAndInvalidPaginationNeverReadReviews() {
        assertThrows(ResourceNotFoundException.class, () -> service.getProductReviews(404L, 0, 10));
        assertThrows(BadRequestException.class, () -> service.getProductReviews(12L, -1, 10));
        assertThrows(BadRequestException.class, () -> service.getProductReviews(12L, 0, 0));
        assertThrows(BadRequestException.class, () -> service.getProductReviews(12L, 0, 51));
        verifyNoInteractions(reviews);
    }
}
