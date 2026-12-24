package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.order.enums.CheckoutSessionSource;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Map;
import java.util.TreeMap;
import java.util.stream.Collectors;

public final class CheckoutSessionTokens {

    private static final SecureRandom RANDOM = new SecureRandom();

    private CheckoutSessionTokens() {
    }

    public static String generateGuestToken() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    public static String sha256Hex(String value) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(value.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hash);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 algorithm not available", e);
        }
    }

    public static String computeFingerprint(CheckoutSessionSource sourceType, Map<Long, Integer> quantities) {
        TreeMap<Long, Integer> sorted = new TreeMap<>(quantities);
        String payload = sourceType.name() + "|" + sorted.entrySet().stream()
                .map(entry -> entry.getKey() + ":" + entry.getValue())
                .collect(Collectors.joining(","));
        return sha256Hex(payload);
    }
}
