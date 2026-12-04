package com.ecommerce.backend.modules.coupon.controller;

import com.ecommerce.backend.config.SecurityConfig;
import com.ecommerce.backend.modules.coupon.dto.response.CustomerCouponResponse;
import com.ecommerce.backend.modules.coupon.enums.DiscountType;
import com.ecommerce.backend.modules.coupon.service.CustomerCouponService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import java.util.List;
import static org.mockito.Mockito.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(CustomerCouponController.class)
@Import(SecurityConfig.class)
class CustomerCouponControllerTest {
    @Autowired MockMvc mvc;
    @MockitoBean CustomerCouponService service;
    @MockitoBean StringRedisTemplate redisTemplate;

    @Test void offersArePublicAndSerializeLongIdsAsStrings() throws Exception {
        when(service.getAvailableCoupons()).thenReturn(List.of(CustomerCouponResponse.builder()
                .id(1850000000000009001L).code("SAVE10").discountType(DiscountType.PERCENTAGE)
                .discountValue(10.0).available(true).remainingUses(5).build()));
        mvc.perform(get("/api/coupon-offers")).andExpect(status().isOk())
                .andExpect(jsonPath("$[0].id").value("1850000000000009001"))
                .andExpect(jsonPath("$[0].available").value(true))
                .andExpect(jsonPath("$[0].discountType").value("PERCENTAGE"));
    }

    @Test void personalEndpointsRequireAuthentication() throws Exception {
        mvc.perform(get("/api/coupons/mine")).andExpect(status().isUnauthorized());
        mvc.perform(post("/api/coupons/11/collect")).andExpect(status().isUnauthorized());
        verifyNoInteractions(service);
    }

    @Test void authenticatedRequestsUseJwtSubjectAndIgnoreClientSuppliedUserId() throws Exception {
        when(service.getCollectedCoupons(7L)).thenReturn(List.of());
        when(service.collect(7L, 11L)).thenReturn(CustomerCouponResponse.builder().id(11L).build());
        mvc.perform(get("/api/coupons/mine?userId=8").with(jwt().jwt(token -> token.subject("7"))))
                .andExpect(status().isOk());
        mvc.perform(post("/api/coupons/11/collect?userId=8").with(jwt().jwt(token -> token.subject("7"))))
                .andExpect(status().isOk());
        verify(service).getCollectedCoupons(7L);
        verify(service).collect(7L, 11L);
        verifyNoMoreInteractions(service);
    }
}
