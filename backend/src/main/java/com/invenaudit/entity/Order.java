package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "orders", indexes = {
 @Index(name = "idx_orders_tenant_date", columnList = "tenant_id, order_date"),
 @Index(name = "idx_orders_customer", columnList = "customer_id, order_date"),
 @Index(name = "idx_orders_created_by", columnList = "created_by, order_date")
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Order {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @Column(name = "external_id", nullable = false, unique = true, updatable = false)
 @Builder.Default
 private UUID externalId = UUID.randomUUID();

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "tenant_id", nullable = false)
 private Tenant tenant;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "customer_id")
 private Customer customer;

 @Column(name = "order_date")
 @Builder.Default
 private LocalDateTime orderDate = LocalDateTime.now();

 @Enumerated(EnumType.STRING)
 @Column(nullable = false)
 @Builder.Default
 private OrderStatus status = OrderStatus.COMPLETED;

 @Enumerated(EnumType.STRING)
 @Column(name = "payment_status", nullable = false)
 @Builder.Default
 private PaymentStatus paymentStatus = PaymentStatus.UNPAID;

 @Column(precision = 15, scale = 2, nullable = false)
 private BigDecimal subtotal;

 @Column(name = "discount_amount", precision = 15, scale = 2)
 @Builder.Default
 private BigDecimal discountAmount = BigDecimal.ZERO;

 @Column(name = "total_amount", precision = 15, scale = 2, nullable = false)
 private BigDecimal totalAmount;

 @Column(name = "paid_amount", precision = 15, scale = 2)
 @Builder.Default
 private BigDecimal paidAmount = BigDecimal.ZERO;

 @Column(columnDefinition = "TEXT")
 private String note;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "created_by", nullable = false)
 private User createdBy;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "cancelled_by")
 private User cancelledBy;

 @Column(name = "cancelled_at")
 private LocalDateTime cancelledAt;

 @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
 @Builder.Default
 private List<OrderItem> items = new ArrayList<>();
}
