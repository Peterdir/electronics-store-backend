package com.ecommerce.backend.modules.order.dto.request;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CheckoutSessionQuoteRequest {

    private String shippingMethod;

    private String couponCode;
}
