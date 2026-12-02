package com.ecommerce.backend.modules.review.dto.response;

import java.util.List;

public record ProductReviewsResponse(
        List<PublicReviewResponse> content,
        PageMetadata page,
        double averageRating) {
    public record PageMetadata(int number, int size, long totalElements, int totalPages) {
    }
}
