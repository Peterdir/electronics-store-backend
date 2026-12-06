package com.ecommerce.backend.modules.order.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CancelOrderRequest {
    @NotBlank(message = "Cancellation reason is required")
    @Size(max = 200, message = "Cancellation reason must not exceed 200 characters.")
    private String reason;
}
