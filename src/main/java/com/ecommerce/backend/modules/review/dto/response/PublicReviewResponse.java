package com.ecommerce.backend.modules.review.dto.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import java.time.Instant;

public record PublicReviewResponse(
        @JsonFormat(shape = JsonFormat.Shape.STRING) Long id,
        String customerName,
        Double rating,
        String reviewText,
        String imageUrl,
        Instant createdAt,
        String adminReply) {
}
