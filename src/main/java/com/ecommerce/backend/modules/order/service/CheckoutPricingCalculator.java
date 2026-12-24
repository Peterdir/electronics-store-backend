package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.brand.enums.BrandStatus;
import com.ecommerce.backend.modules.category.enums.CategoryStatus;
import com.ecommerce.backend.modules.coupon.entity.Coupon;
import com.ecommerce.backend.modules.coupon.enums.DiscountType;
import com.ecommerce.backend.modules.order.enums.ShippingMethod;
import com.ecommerce.backend.modules.product.entity.Product;
import com.ecommerce.backend.modules.product.entity.ProductVariant;
import com.ecommerce.backend.modules.product.enums.ProductStatus;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.Optional;

public final class CheckoutPricingCalculator {

    private CheckoutPricingCalculator() {
    }

    public static BigDecimal calculateShippingFee(String shippingMethod) {
        return ShippingMethod.from(shippingMethod).getFee();
    }

    public static Optional<String> validateCoupon(Coupon coupon, BigDecimal subtotal, Instant now) {
        if (!Boolean.TRUE.equals(coupon.getIsActive())) {
            return Optional.of("Invalid or expired voucher code.");
        }
        if (coupon.getStartDate() != null && now.isBefore(coupon.getStartDate())) {
            return Optional.of("Invalid or expired voucher code.");
        }
        if (coupon.getEndDate() != null && now.isAfter(coupon.getEndDate())) {
            return Optional.of("Invalid or expired voucher code.");
        }
        int usedCount = coupon.getUsedCount() != null ? coupon.getUsedCount() : 0;
        if (coupon.getUsageLimit() != null && usedCount >= coupon.getUsageLimit()) {
            return Optional.of("This voucher has reached its usage limit.");
        }
        if (coupon.getMinOrderValue() != null && subtotal.compareTo(coupon.getMinOrderValue()) < 0) {
            return Optional.of("Order value does not meet the minimum requirement.");
        }
        return Optional.empty();
    }

    public static BigDecimal calculateDiscount(Coupon coupon, BigDecimal subtotal) {
        if (coupon.getDiscountType() != null && coupon.getDiscountType() == DiscountType.PERCENTAGE) {
            return subtotal.multiply(BigDecimal.valueOf(coupon.getDiscountValue()))
                    .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
        }
        return BigDecimal.valueOf(coupon.getDiscountValue()).min(subtotal);
    }

    public static BigDecimal calculateTotalPrice(BigDecimal subtotal, BigDecimal shippingFee, BigDecimal discount) {
        BigDecimal total = subtotal.add(shippingFee).subtract(discount);
        return total.compareTo(BigDecimal.ZERO) < 0 ? BigDecimal.ZERO : total;
    }

    public static boolean isVariantPurchasable(ProductVariant variant) {
        if (variant == null || variant.getStatus() != ProductStatus.ACTIVE) {
            return false;
        }
        Product product = variant.getProduct();
        if (product == null || product.getStatus() != ProductStatus.ACTIVE) {
            return false;
        }
        if (product.getCategory() != null && product.getCategory().getStatus() != CategoryStatus.ACTIVE) {
            return false;
        }
        if (product.getBrand() != null && product.getBrand().getStatus() != BrandStatus.ACTIVE) {
            return false;
        }
        return true;
    }
}
