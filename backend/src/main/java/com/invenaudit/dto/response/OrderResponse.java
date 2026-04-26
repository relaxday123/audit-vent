package com.invenaudit.dto.response;

import com.invenaudit.entity.Order;
import com.invenaudit.entity.OrderItem;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Data @Builder
public class OrderResponse {
 private UUID id;
 private Long customerId;
 private String customerName;
 private String status;
 private String paymentStatus;
 private BigDecimal subtotal;
 private BigDecimal discountAmount;
 private BigDecimal totalAmount;
 private BigDecimal paidAmount;
 private String note;
 private LocalDateTime orderDate;
 private String createdByName;
 private List<OrderItemResponse> items;

 @Data @Builder
 public static class OrderItemResponse {
 private Long productId;
 private String productName;
 private String priceTier;
 private BigDecimal unitPrice;
 private BigDecimal quantity;
 private BigDecimal discount;
 private BigDecimal total;
 }

 public static OrderResponse from(Order o) {
 return OrderResponse.builder()
 .id(o.getExternalId())
 .customerId(o.getCustomer() != null ? o.getCustomer().getId() : null)
 .customerName(o.getCustomer() != null ? o.getCustomer().getName() : null)
 .status(o.getStatus().name())
 .paymentStatus(o.getPaymentStatus().name())
 .subtotal(o.getSubtotal())
 .discountAmount(o.getDiscountAmount())
 .totalAmount(o.getTotalAmount())
 .paidAmount(o.getPaidAmount())
 .note(o.getNote())
 .orderDate(o.getOrderDate())
 .createdByName(o.getCreatedBy().getFullName())
 .items(o.getItems().stream().map(oi -> OrderItemResponse.builder()
 .productId(oi.getProduct().getId())
 .productName(oi.getProduct().getName())
 .priceTier(oi.getPriceTier().name())
 .unitPrice(oi.getUnitPrice())
 .quantity(oi.getQuantity())
 .discount(oi.getDiscount())
 .total(oi.getTotal())
 .build()).collect(Collectors.toList()))
 .build();
 }
}
