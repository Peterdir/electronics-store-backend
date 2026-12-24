package com.ecommerce.backend.modules.order.constant;

public final class CheckoutHeaders {

    public static final String GUEST_CHECKOUT_TOKEN = "X-Guest-Checkout-Token";
    public static final String IDEMPOTENCY_KEY = "Idempotency-Key";
    public static final String FORWARDED_FOR = "X-Forwarded-For";

    private CheckoutHeaders() {
    }
}
