package com.ecommerce.backend.modules.order.enums;

import lombok.Getter;
import lombok.RequiredArgsConstructor;

import java.math.BigDecimal;

@Getter
@RequiredArgsConstructor
public enum ShippingMethod {

    STANDARD(new BigDecimal("30000")),
    EXPRESS(new BigDecimal("55000"));

    private final BigDecimal fee;

    public static ShippingMethod from(String value) {
        if (value == null) {
            return STANDARD;
        }
        return "EXPRESS".equalsIgnoreCase(value.trim()) ? EXPRESS : STANDARD;
    }
}
