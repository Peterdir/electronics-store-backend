package com.ecommerce.backend.modules.order.dto.internal;

import com.fasterxml.jackson.annotation.JsonIgnore;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;

/** Internal service result used to create the HttpOnly cookie, not an API response. */
@Getter
@Builder
@AllArgsConstructor
public class GuestOrderSessionGrant {

    private Long orderId;

    @JsonIgnore
    private String token;
}
