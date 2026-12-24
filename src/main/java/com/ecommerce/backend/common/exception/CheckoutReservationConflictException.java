package com.ecommerce.backend.common.exception;

import com.ecommerce.backend.modules.order.dto.response.CheckoutReservationIssueResponse;
import lombok.Getter;

import java.util.List;

@Getter
public class CheckoutReservationConflictException extends RuntimeException {

    private final List<CheckoutReservationIssueResponse> issues;

    public CheckoutReservationConflictException(String message, List<CheckoutReservationIssueResponse> issues) {
        super(message);
        this.issues = issues;
    }
}
