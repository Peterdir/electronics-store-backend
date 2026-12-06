package com.ecommerce.backend.modules.order.service;

public interface OrderEmailDeliveryService {
    void deliver(Long emailId);

    void cleanExpired();
}
