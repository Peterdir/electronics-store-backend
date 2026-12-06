package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.modules.order.entity.Order;

public interface OrderNotificationService {
    void enqueueGuestUpdate(Order order);

    void enqueueAccessLink(Order order);
}
