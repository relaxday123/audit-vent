package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "order_returns")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class OrderReturn {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "order_id", nullable = false)
 private Order order;

 @Column(name = "return_date")
 @Builder.Default
 private LocalDateTime returnDate = LocalDateTime.now();

 @Column(name = "total_refund", precision = 15, scale = 2, nullable = false)
 private BigDecimal totalRefund;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "created_by", nullable = false)
 private User createdBy;
}
