package com.ecommerce.backend.modules.returnrequest.mapper;

import com.ecommerce.backend.modules.returnrequest.dto.response.ReturnRequestResponse;
import com.ecommerce.backend.modules.returnrequest.entity.ReturnRequest;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class ReturnRequestMapper {

    public ReturnRequestResponse toResponse(ReturnRequest returnRequest) {
        if (returnRequest == null) {
            return null;
        }

        List<String> imageUrls = returnRequest.getImageUrls() != null
                ? new ArrayList<>(returnRequest.getImageUrls())
                : List.of();

        return ReturnRequestResponse.builder()
                .id(returnRequest.getId())
                .orderId(returnRequest.getOrder() != null ? returnRequest.getOrder().getId() : null)
                .orderItemId(returnRequest.getOrderItem() != null ? returnRequest.getOrderItem().getId() : null)
                .quantity(returnRequest.getQuantity())
                .reason(returnRequest.getReason())
                .description(returnRequest.getDescription())
                .adminNote(returnRequest.getAdminNote())
                .status(returnRequest.getStatus())
                .refundAmount(returnRequest.getRefundAmount())
                .imageUrls(imageUrls)
                .createdAt(returnRequest.getCreatedAt())
                .updatedAt(returnRequest.getUpdatedAt())
                .build();
    }

}
