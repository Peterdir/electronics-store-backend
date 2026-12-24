package com.ecommerce.backend.modules.order.dto.response;

import com.ecommerce.backend.modules.order.enums.CheckoutSessionSource;
import com.ecommerce.backend.modules.order.enums.CheckoutSessionStatus;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

@Getter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@JsonInclude(JsonInclude.Include.NON_NULL)
public class CheckoutSessionResponse {

    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long sessionId;

    private CheckoutSessionSource sourceType;
    private CheckoutSessionStatus status;

    private Instant expiresAt;
    private Instant serverTime;

    private BigDecimal subtotal;
    private List<CheckoutSessionItemResponse> items;

    private String guestCheckoutToken;
}
