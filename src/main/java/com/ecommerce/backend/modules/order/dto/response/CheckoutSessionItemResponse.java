package com.ecommerce.backend.modules.order.dto.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.*;

import java.math.BigDecimal;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CheckoutSessionItemResponse {

    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long productVariantId;

    private String productName;
    private String variantSku;
    private String imageUrl;
    private BigDecimal unitPrice;
    private Integer quantity;
    private BigDecimal subtotal;
}
