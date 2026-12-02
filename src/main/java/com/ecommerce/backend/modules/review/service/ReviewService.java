package com.ecommerce.backend.modules.review.service;

import com.ecommerce.backend.modules.review.dto.request.ReviewReplyRequest;
import com.ecommerce.backend.modules.review.dto.request.ReviewRequest;
import com.ecommerce.backend.modules.review.dto.request.UpdateReviewRequest;
import com.ecommerce.backend.modules.review.dto.response.AdminReviewResponse;
import com.ecommerce.backend.modules.review.dto.response.PendingReviewResponse;
import com.ecommerce.backend.modules.review.dto.response.ReviewResponse;
import com.ecommerce.backend.modules.review.dto.response.ProductReviewsResponse;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

public interface ReviewService {

    ProductReviewsResponse getProductReviews(Long productId, int page, int size);

    List<ReviewResponse> getReviewedHistory(Long userId);

    List<PendingReviewResponse> getPendingReviews(Long userId);

    ReviewResponse createReview(Long userId, ReviewRequest request, MultipartFile image);

    ReviewResponse updateReview(Long userId, Long reviewId, UpdateReviewRequest request, MultipartFile image);

    void deleteReview(Long userId, Long reviewId);

    Page<AdminReviewResponse> getReviewsForAdmin(Double rating, String productName, Pageable pageable);

    void toggleReviewVisibility(Long reviewId);

    void replyToReview(Long reviewId, ReviewReplyRequest request);
}
