package com.ecommerce.backend.config;

import com.github.benmanes.caffeine.cache.Caffeine;
import org.springframework.cache.Cache;
import org.springframework.cache.CacheManager;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.cache.caffeine.CaffeineCache;
import org.springframework.cache.support.SimpleCacheManager;
import org.springframework.cache.transaction.TransactionAwareCacheDecorator;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;
import java.util.List;

@Configuration
@EnableCaching(order = 1)
public class CacheConfig {

    @Bean
    public CacheManager cacheManager() {
        SimpleCacheManager manager = new SimpleCacheManager();
        manager.setCaches(List.of(
                buildCache(CacheNames.CATEGORIES, 50, Duration.ofMinutes(10)),
                buildCache(CacheNames.BRANDS, 100, Duration.ofMinutes(10)),
                buildCache(CacheNames.PRODUCTS, 150, Duration.ofMinutes(2)),
                buildCache(CacheNames.PRODUCT_DETAILS, 200, Duration.ofSeconds(60)),
                buildCache(CacheNames.PRODUCT_SUGGESTIONS, 300, Duration.ofMinutes(5)),
                buildCache(CacheNames.PRODUCT_REVIEWS, 200, Duration.ofMinutes(2))
        ));
        return manager;
    }

    private Cache buildCache(String name, long maxSize, Duration ttl) {
        CaffeineCache caffeineCache = new CaffeineCache(name, Caffeine.newBuilder()
                .maximumSize(maxSize)
                .expireAfterWrite(ttl)
                .build());
        // Đảm bảo @CacheEvict chỉ xóa cache SAU KHI transaction MySQL đã commit thành công
        return new TransactionAwareCacheDecorator(caffeineCache);
    }
}
