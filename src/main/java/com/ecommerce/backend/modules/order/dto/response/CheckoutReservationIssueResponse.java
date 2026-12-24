package com.ecommerce.backend.modules.order.dto.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.*;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CheckoutReservationIssueResponse {

    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long variantId;

    private String productName;
    private Integer requested;
    private Long available;
    private String message;
}
