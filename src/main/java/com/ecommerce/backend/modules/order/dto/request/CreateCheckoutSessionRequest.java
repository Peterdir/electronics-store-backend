package com.ecommerce.backend.modules.order.dto.request;

import com.ecommerce.backend.modules.order.enums.CheckoutSessionSource;
import jakarta.validation.Valid;
import lombok.*;

import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CreateCheckoutSessionRequest {

    private CheckoutSessionSource sourceType;

    @Valid
    private List<CheckoutItem> items;
}
