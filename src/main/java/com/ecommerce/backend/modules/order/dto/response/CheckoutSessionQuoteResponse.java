package com.ecommerce.backend.modules.order.dto.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.*;

import java.math.BigDecimal;
import java.time.Instant;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@JsonInclude(JsonInclude.Include.NON_NULL)
public class CheckoutSessionQuoteResponse {

    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long sessionId;

    private BigDecimal subtotal;
    private BigDecimal shippingFee;
    private String couponCode;
    private Boolean couponValid;
    private String couponMessage;
    private BigDecimal discountAmount;
    private BigDecimal totalPrice;

    private Instant expiresAt;
    private Instant serverTime;
}
