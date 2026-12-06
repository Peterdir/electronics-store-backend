package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.modules.order.dto.request.CancelOrderRequest;
import com.ecommerce.backend.modules.order.dto.response.OrderDetailUserResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderItemResponse;
import com.ecommerce.backend.modules.order.dto.response.OrderPaymentResponse;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class GuestOrderServiceImpl implements GuestOrderService {
    private final GuestOrderAccessService guestOrderAccessService;
    private final OrderRepository orders;
    private final OrderAdminService orderAdminService;

    @Override
    @Transactional(readOnly = true)
    public OrderDetailUserResponse detail(Long id, String token) {
        guestOrderAccessService.authorize(id, token);
        return response(load(id, false));
    }

    @Override
    @Transactional
    public OrderDetailUserResponse cancel(Long id, String token, String reason) {
        guestOrderAccessService.authorize(id, token);
        Order order = load(id, true);
        if (!canAct(order)) throw new BadRequestException("Đơn hàng không còn có thể hủy.");
        orderAdminService.cancelOrder(id, new CancelOrderRequest(reason.trim()), "Guest (email verified)");
        return response(order);
    }

    @Override
    @Transactional(readOnly = true)
    public OrderPaymentResponse pay(Long id, String token) {
        guestOrderAccessService.authorize(id, token);
        Order order = load(id, false);
        if (!canAct(order) || order.getPaymentStatus() != PaymentStatus.UNPAID) {
            throw new BadRequestException("Đơn hàng không còn có thể thanh toán.");
        }
        return OrderPaymentResponse.builder().orderId(id).paymentStatus(order.getPaymentStatus())
                .paymentMethod(order.getPaymentMethod()).totalPrice(order.getTotalPrice())
                .message("Tiếp tục thanh toán qua VNPay.").paymentUrl("/api/payments/vnpay/create?orderId=" + id).build();
    }

    private Order load(Long id, boolean lock) {
        Order order = (lock ? orders.findByIdForUpdate(id) : orders.findById(id))
                .orElseThrow(() -> new AccessDeniedException("Không thể truy cập đơn hàng."));
        if (order.getUser() != null) throw new AccessDeniedException("Không thể truy cập đơn hàng.");
        return order;
    }
    private boolean canAct(Order order) {
        return order.getOrderStatus() == OrderStatus.PENDING || order.getOrderStatus() == OrderStatus.PROCESSING;
    }
    private OrderDetailUserResponse response(Order order) {
        return OrderDetailUserResponse.builder().id(order.getId())
                .recipientName(order.getRecipientName()).recipientPhone(order.getRecipientPhone())
                .shippingAddress(order.getShippingAddress()).subtotal(order.getSubtotal())
                .shippingFee(order.getShippingFee()).couponCode(order.getCouponCode())
                .discountAmount(order.getDiscountAmount()).totalPrice(order.getTotalPrice())
                .orderStatus(order.getEffectiveOrderStatus()).paymentStatus(order.getPaymentStatus())
                .paymentMethod(order.getPaymentMethod()).cancelReason(order.getCancelReason())
                .cancelledAt(order.getCancelledAt()).createdAt(order.getCreatedAt()).updatedAt(order.getUpdatedAt())
                .canCancel(canAct(order)).canPay(canAct(order) && order.getPaymentStatus() == PaymentStatus.UNPAID)
                .canBuyAgain(false).items(order.getItems().stream().map(item -> OrderItemResponse.builder()
                        .id(item.getId()).variantId(item.getProductVariant() == null ? null : item.getProductVariant().getId())
                        .productName(item.getProductName()).variantSku(item.getVariantSku()).thumbnailUrl(item.getThumbnailUrl())
                        .unitPrice(item.getUnitPrice()).quantity(item.getQuantity()).subtotal(item.getSubtotal()).build()).toList())
                .build();
    }
}
