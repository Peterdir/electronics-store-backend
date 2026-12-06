package com.ecommerce.backend.modules.order.dto.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class GuestOrderSessionResponse {
    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long orderId;
}
