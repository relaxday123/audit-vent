package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;

@Entity
@Table(name = "order_items")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class OrderItem {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "order_id", nullable = false)
 private Order order;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "product_id", nullable = false)
 private Product product;

 @Enumerated(EnumType.STRING)
 @Column(name = "price_tier", nullable = false)
 private PriceTier priceTier;

 @Column(name = "unit_price", precision = 15, scale = 2, nullable = false)
 private BigDecimal unitPrice;

 @Column(precision = 15, scale = 3, nullable = false)
 private BigDecimal quantity;

 @Column(precision = 15, scale = 2)
 @Builder.Default
 private BigDecimal discount = BigDecimal.ZERO;

 @Column(precision = 15, scale = 2, nullable = false)
 private BigDecimal total;
}
