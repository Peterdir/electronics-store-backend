package com.ecommerce.backend.modules.returnrequest.service;

import com.ecommerce.backend.common.exception.BadRequestException;
import com.ecommerce.backend.common.exception.DuplicateResourceException;
import com.ecommerce.backend.common.exception.ResourceNotFoundException;
import com.ecommerce.backend.common.service.FileStorageService;
import com.ecommerce.backend.common.utils.FileValidator;
import com.ecommerce.backend.config.CacheNames;
import com.ecommerce.backend.modules.auth.entity.User;
import com.ecommerce.backend.modules.auth.repository.UserRepository;
import com.ecommerce.backend.modules.inventory.dto.internal.StockBalanceProjection;
import com.ecommerce.backend.modules.inventory.entity.InventoryHistory;
import com.ecommerce.backend.modules.inventory.enums.InventoryAction;
import com.ecommerce.backend.modules.inventory.repository.InventoryHistoryRepository;
import com.ecommerce.backend.modules.inventory.repository.InventoryRepository;
import com.ecommerce.backend.modules.order.entity.Order;
import com.ecommerce.backend.modules.order.entity.OrderItem;
import com.ecommerce.backend.modules.order.enums.OrderStatus;
import com.ecommerce.backend.modules.order.enums.PaymentStatus;
import com.ecommerce.backend.modules.order.repository.OrderItemRepository;
import com.ecommerce.backend.modules.order.repository.OrderRepository;
import com.ecommerce.backend.modules.product.entity.ProductVariant;
import com.ecommerce.backend.modules.returnrequest.dto.request.ReturnRequestCreateRequest;
import com.ecommerce.backend.modules.returnrequest.dto.request.ReturnRequestProcessRequest;
import com.ecommerce.backend.modules.returnrequest.dto.response.ReturnRequestResponse;
import com.ecommerce.backend.modules.returnrequest.entity.ReturnRequest;
import com.ecommerce.backend.modules.returnrequest.enums.ReturnStatus;
import com.ecommerce.backend.modules.returnrequest.mapper.ReturnRequestMapper;
import com.ecommerce.backend.modules.returnrequest.repository.ReturnRequestRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class ReturnRequestServiceImpl implements ReturnRequestService {

    private final ReturnRequestRepository returnRequestRepository;
    private final OrderItemRepository orderItemRepository;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;
    private final InventoryRepository inventoryRepository;
    private final InventoryHistoryRepository inventoryHistoryRepository;
    private final FileStorageService fileStorageService;
    private final ReturnRequestMapper returnRequestMapper;

    @Override
    public ReturnRequestResponse createReturnRequest(Long userId, ReturnRequestCreateRequest request) {

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        OrderItem orderItem = orderItemRepository.findById(request.getOrderItemId())
                .orElseThrow(() -> new ResourceNotFoundException("Order item not found"));

        Order order = orderRepository.findByIdForUpdate(orderItem.getOrder().getId())
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        if (!order.getUser().getId().equals(userId)) {
            throw new AccessDeniedException("You do not have permission to access this order item.");
        }

        if (order.getOrderStatus() == null || !order.getOrderStatus().hasBeenDelivered()) {
            throw new BadRequestException("Only delivered orders can be returned.");
        }

        Instant returnDeadline = order.getReturnDeadline();
        if (Instant.now().isAfter(returnDeadline)) {
            throw new BadRequestException("The return period (7 days) for this item has expired.");
        }

        if (request.getQuantity() > orderItem.getQuantity()) {
            throw new BadRequestException("Return quantity cannot exceed the purchased quantity (" + orderItem.getQuantity() + ").");
        }

        if (returnRequestRepository.existsByOrderItemId(orderItem.getId())) {
            throw new DuplicateResourceException("A return request already exists for this order item.");
        }

        List<String> uploadedImageUrls = new ArrayList<>();
        List<MultipartFile> images = request.getImages() == null ? List.of() : request.getImages();
        String reason = request.getReason().trim();
        boolean requiresImages = "Sản phẩm bị lỗi hoặc không hoạt động".equals(reason)
                || "Sản phẩm bị hư hỏng, móp méo hoặc vỡ".equals(reason);

        if (requiresImages && images.isEmpty()) {
            throw new BadRequestException("Please upload at least one image as proof of the issue.");
        }

        if (images.size() > 5) {
            throw new BadRequestException("You can upload a maximum of 5 images.");
        }

        for (MultipartFile file : images) {
            FileValidator.validateImageFile(file);
            String url = fileStorageService.uploadFile(file, "returns");
            uploadedImageUrls.add(url);
        }

        ReturnRequest returnRequest = ReturnRequest.builder()
                .user(user)
                .order(order)
                .orderItem(orderItem)
                .quantity(request.getQuantity())
                .reason(reason)
                .description(request.getDescription())
                .status(ReturnStatus.PENDING)
                .imageUrls(uploadedImageUrls)
                .build();

        ReturnRequest savedRequest = returnRequestRepository.save(returnRequest);
        order.setReturnDeadline(returnDeadline);
        order.getReturnRequests().add(savedRequest);
        orderItem.setReturnRequest(savedRequest);
        order.setOrderStatus(OrderStatus.RETURN_REQUESTED);

        return returnRequestMapper.toResponse(savedRequest);
    }

    @Override
    @Transactional(readOnly = true)
    public Page<ReturnRequestResponse> getReturnRequestsByStatus(ReturnStatus status, int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by("createdAt").descending());

        Page<ReturnRequest> returnRequests = returnRequestRepository.findByStatus(status, pageable);

        return returnRequests.map(returnRequestMapper::toResponse);
    }

    @Override
    @CacheEvict(value = CacheNames.PRODUCT_DETAILS, allEntries = true)
    public ReturnRequestResponse processReturnRequest(Long id, ReturnRequestProcessRequest request) {
        ReturnRequest returnRequest = returnRequestRepository.findByIdForUpdate(id)
                .orElseThrow(() -> new ResourceNotFoundException("Return request not found"));

        if (returnRequest.getStatus() != ReturnStatus.PENDING) {
            throw new BadRequestException("This return request has already been processed or cancelled.");
        }

        Order order = orderRepository.findByIdForUpdate(returnRequest.getOrder().getId())
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));
        order.setReturnDeadline(order.getReturnDeadline());

        if (request.getStatus() == ReturnStatus.APPROVED) {
            returnRequest.setStatus(ReturnStatus.APPROVED);

            ProductVariant variant = returnRequest.getOrderItem().getProductVariant();
            if (variant == null || variant.getId() == null) {
                throw new IllegalStateException("Return request item missing product variant.");
            }

            Instant now = Instant.now();
            int updated = inventoryRepository.addStock(variant.getId(), returnRequest.getQuantity(), now);
            if (updated != 1) {
                throw new IllegalStateException("Missing inventory when restocking variant: " + variant.getId());
            }

            StockBalanceProjection balance = inventoryRepository.findStockBalance(variant.getId())
                    .orElseThrow(() -> new IllegalStateException("Missing inventory after restock: " + variant.getId()));

            inventoryHistoryRepository.save(InventoryHistory.builder()
                    .inventory(balance.getInventory())
                    .action(InventoryAction.ADD)
                    .quantityChanged(Long.valueOf(returnRequest.getQuantity()))
                    .finalStock(balance.getRemaining())
                    .reason("Restocked from approved return request #" + returnRequest.getId())
                    .performedBy("Admin")
                    .createdAt(now)
                    .build());

            BigDecimal refundAmount = calculateRefundAmount(order, returnRequest);
            returnRequest.setRefundAmount(refundAmount);
            if (order.getPaymentStatus() == PaymentStatus.PAID && refundAmount.compareTo(BigDecimal.ZERO) > 0) {
                order.setPaymentStatus(PaymentStatus.PENDING_REFUND);
            }

        } else if (request.getStatus() == ReturnStatus.REJECTED) {
            if (request.getRejectReason() == null || request.getRejectReason().trim().isEmpty()) {
                throw new BadRequestException("Please provide a reason for rejecting the return request.");
            }
            returnRequest.setStatus(ReturnStatus.REJECTED);
            returnRequest.setAdminNote(request.getRejectReason());
        } else {
             throw new BadRequestException("Invalid return status in request.");
        }

        order.setOrderStatus(order.getEffectiveOrderStatus());
        return returnRequestMapper.toResponse(returnRequestRepository.save(returnRequest));
    }

    private BigDecimal calculateRefundAmount(Order order, ReturnRequest currentRequest) {
        OrderItem item = currentRequest.getOrderItem();
        BigDecimal unitPrice = item != null && item.getUnitPrice() != null ? item.getUnitPrice() : BigDecimal.ZERO;
        int qty = currentRequest.getQuantity() != null ? currentRequest.getQuantity() : 0;
        if (qty <= 0 || unitPrice.compareTo(BigDecimal.ZERO) <= 0) {
            return BigDecimal.ZERO;
        }

        BigDecimal lineGross = unitPrice.multiply(BigDecimal.valueOf(qty));
        BigDecimal orderSubtotal = order.getSubtotal() != null ? order.getSubtotal() : BigDecimal.ZERO;
        BigDecimal orderDiscount = order.getDiscountAmount() != null ? order.getDiscountAmount() : BigDecimal.ZERO;
        BigDecimal netItemsTotal = orderSubtotal.subtract(orderDiscount).max(BigDecimal.ZERO);

        BigDecimal proportional;
        if (orderSubtotal.compareTo(BigDecimal.ZERO) > 0) {
            proportional = lineGross.multiply(netItemsTotal)
                    .divide(orderSubtotal, 0, RoundingMode.HALF_UP);
        } else {
            proportional = lineGross;
        }

        BigDecimal alreadyRefunded = order.getReturnRequests() == null
                ? BigDecimal.ZERO
                : order.getReturnRequests().stream()
                        .filter(r -> r != currentRequest
                                && (currentRequest.getId() == null || !currentRequest.getId().equals(r.getId()))
                                && r.getStatus() == ReturnStatus.APPROVED
                                && r.getRefundAmount() != null)
                        .map(ReturnRequest::getRefundAmount)
                        .reduce(BigDecimal.ZERO, BigDecimal::add);

        BigDecimal remainingCap = orderSubtotal.compareTo(BigDecimal.ZERO) > 0
                ? netItemsTotal.subtract(alreadyRefunded).max(BigDecimal.ZERO)
                : proportional;

        return proportional.min(remainingCap).max(BigDecimal.ZERO);
    }
}
