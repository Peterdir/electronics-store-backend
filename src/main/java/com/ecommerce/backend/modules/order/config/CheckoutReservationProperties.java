package com.ecommerce.backend.modules.order.config;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Getter
@Setter
@Component
@ConfigurationProperties(prefix = "app.checkout")
public class CheckoutReservationProperties {

    private long reservationTtlSeconds = 600L;
    private int rateLimitMaxSessions = 15;
    private long rateLimitWindowSeconds = 600L;
    private String rateLimitKeyPrefix = "checkout-session:create:";
}
