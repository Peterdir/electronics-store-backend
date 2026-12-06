package com.ecommerce.backend.modules.order.service;

import com.ecommerce.backend.common.service.MailService;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.OrderEmailOutbox;
import com.ecommerce.backend.modules.order.repository.GuestOrderTokenRepository;
import com.ecommerce.backend.modules.order.repository.OrderEmailOutboxRepository;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.Duration;
import java.time.Instant;

@Service
@RequiredArgsConstructor
@Slf4j
public class OrderEmailDeliveryServiceImpl implements OrderEmailDeliveryService {
    private final OrderEmailOutboxRepository outbox;
    private final OrderRepository orders;
    private final GuestOrderAccessService guestOrderAccessService;
    private final GuestOrderTokenRepository tokens;
    private final MailService mailService;
    @Value("${app.frontend-url:http://localhost:3000}")
    private String frontendUrl;

    @Override
    @Transactional
    public void deliver(Long id) {
        OrderEmailOutbox email = outbox.findForUpdate(id).orElse(null);
        Instant now = Instant.now();
        if (email == null || email.getDeliveredAt() != null || email.getAttempts() >= 10 || email.getNextAttemptAt().isAfter(now)) return;
        email.setAttempts(email.getAttempts() + 1);
        Order order = orders.findById(email.getOrderId()).orElse(null);
        if (order == null || order.getUser() != null || !email.getEmail().equalsIgnoreCase(order.getContactEmail())) {
            email.setDeliveredAt(now);
            return;
        }
        try {
            String link = frontendUrl.replaceAll("/+$", "") + "/track-order#token=" + guestOrderAccessService.issueLink(order);
            String status = orderLabel(email.getOrderStatus());
            String payment = paymentLabel(email.getPaymentStatus());
            String subject = "ACCESS".equals(email.getKind()) ? "Liên kết tra cứu đơn #" + order.getId()
                    : "Đơn #" + order.getId() + " — " + status;
            String body = "Mã đơn: " + order.getId() + "\nTrạng thái đơn: " + status
                    + "\nThanh toán: " + payment + "\nTổng tiền: " + order.getTotalPrice().toPlainString() + " VND"
                    + "\n\nXem trạng thái mới nhất và quản lý đơn hàng:\n" + link
                    + "\n\nLiên kết dùng một lần, có hiệu lực 30 phút. Không chia sẻ liên kết này."
                    + "\nNếu liên kết hết hạn, mở " + frontendUrl.replaceAll("/+$", "") + "/track-order để yêu cầu liên kết mới.";
            mailService.sendGuestOrderEmail(email.getEmail(), subject, body);
            email.setDeliveredAt(Instant.now());
        } catch (Exception ex) {
            email.setNextAttemptAt(Instant.now().plusSeconds(Math.min(3600, 30L << Math.min(email.getAttempts(), 6))));
            log.warn("Guest order email {} failed (attempt {}); delivery will be retried", id, email.getAttempts());
        }
    }

    @Override
    @Transactional
    public void cleanExpired() {
        tokens.deleteByExpiresAtBefore(Instant.now().minus(Duration.ofDays(1)));
        outbox.deleteByDeliveredAtBefore(Instant.now().minus(Duration.ofDays(30)));
    }
    private String orderLabel(String value) {
        return switch (value) {
            case "PENDING" -> "Chờ xác nhận"; case "PROCESSING" -> "Đang xử lý";
            case "SHIPPED" -> "Đang giao"; case "DELIVERED" -> "Đã giao"; case "CANCELLED" -> "Đã hủy";
            default -> value;
        };
    }
    private String paymentLabel(String value) {
        return switch (value) {
            case "PAID" -> "Đã thanh toán"; case "UNPAID" -> "Chưa thanh toán";
            case "PENDING_REFUND" -> "Chờ hoàn tiền"; case "REFUNDED" -> "Đã hoàn tiền";
            default -> value;
        };
    }
}
