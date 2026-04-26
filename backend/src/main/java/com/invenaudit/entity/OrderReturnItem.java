package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;

@Entity
@Table(name = "order_return_items")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class OrderReturnItem {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "return_id", nullable = false)
 private OrderReturn orderReturn;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "product_id", nullable = false)
 private Product product;

 @Column(precision = 15, scale = 3, nullable = false)
 private BigDecimal quantity;

 @Column(name = "unit_price", precision = 15, scale = 2, nullable = false)
 private BigDecimal unitPrice;
}
