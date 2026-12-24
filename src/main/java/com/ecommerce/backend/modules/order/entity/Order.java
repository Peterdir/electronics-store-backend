package com.ecommerce.backend.modules.order.entity;

import com.ecommerce.backend.common.utils.Tsid;
import com.ecommerce.backend.modules.auth.entity.User;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentMethod;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.returnrequest.entity.ReturnRequest;
import com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus;
import java.time.temporal.ChronoUnit;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.BatchSize;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "orders")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Order {

    @Id
    @Tsid
    @JsonFormat(shape = JsonFormat.Shape.STRING)
    private Long id;

    private String recipientName;

    private String recipientPhone;

    private String shippingAddress;

    private BigDecimal subtotal;

    @Builder.Default
    private BigDecimal shippingFee = BigDecimal.ZERO;

    private String couponCode;

    @Builder.Default
    private BigDecimal discountAmount = BigDecimal.ZERO;

    private BigDecimal totalPrice;

    @Enumerated(EnumType.STRING)
    private OrderStatus orderStatus;

    @Enumerated(EnumType.STRING)
    private PaymentStatus paymentStatus;

    @Enumerated(EnumType.STRING)
    private PaymentMethod paymentMethod;

    private String cancelReason;
    private Instant cancelledAt;

    @Column(name = "contact_email", length = 254)
    private String contactEmail;

    private Instant createdAt;
    private Instant updatedAt;
    private Instant returnDeadline;

    @Column(name = "payment_due_at")
    private Instant paymentDueAt;

    public Instant getReturnDeadline() {
        if (returnDeadline != null) return returnDeadline;
        return updatedAt != null && orderStatus != null && orderStatus.hasBeenDelivered()
                ? updatedAt.plus(7, ChronoUnit.DAYS) : null;
    }

    public OrderStatus getEffectiveOrderStatus() {
        if (returnRequests.stream().anyMatch(request -> request.getStatus() == ReturnStatus.PENDING)) {
            return OrderStatus.RETURN_REQUESTED;
        }
        if (returnRequests.stream().anyMatch(request -> request.getStatus() == ReturnStatus.APPROVED)) {
            return OrderStatus.RETURNED;
        }
        if (returnRequests.stream().anyMatch(request -> request.getStatus() == ReturnStatus.REJECTED)) {
            return OrderStatus.RETURN_REJECTED;
        }
        return orderStatus;
    }

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    @BatchSize(size = 20)
    private List<OrderItem> items = new ArrayList<>();

    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<ReturnRequest> returnRequests = new ArrayList<>();

    @PrePersist
    protected void onCreate() {
        this.createdAt = Instant.now();
        this.updatedAt = Instant.now();
    }

    @PreUpdate
    protected void onUpdate() {
        this.updatedAt = Instant.now();
    }
}
