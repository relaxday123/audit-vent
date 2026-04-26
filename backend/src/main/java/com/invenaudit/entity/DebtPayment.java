package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "debt_payments")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class DebtPayment {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "customer_id", nullable = false)
 private Customer customer;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "order_id")
 private Order order;

 @Column(precision = 15, scale = 2, nullable = false)
 private BigDecimal amount;

 @Column(columnDefinition = "TEXT")
 private String note;

 @Column(name = "paid_at")
 @Builder.Default
 private LocalDateTime paidAt = LocalDateTime.now();

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "created_by", nullable = false)
 private User createdBy;
}
