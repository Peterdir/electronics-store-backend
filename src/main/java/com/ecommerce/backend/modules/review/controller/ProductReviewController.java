package com.ecommerce.backend.modules.review.controller;

import com.ecommerce.backend.modules.review.dto.response.ProductReviewsResponse;
import com.ecommerce.backend.modules.review.service.ReviewService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/products")
public class ProductReviewController {
    private final ReviewService reviewService;

    @GetMapping("/{id}/reviews")
    public ResponseEntity<ProductReviewsResponse> getProductReviews(
            @PathVariable Long id,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        return ResponseEntity.ok(reviewService.getProductReviews(id, page, size));
    }
}
