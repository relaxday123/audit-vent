package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "product_prices", uniqueConstraints = {
 @UniqueConstraint(columnNames = {"product_id", "tier"})
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class ProductPrice {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "product_id", nullable = false)
 private Product product;

 @Enumerated(EnumType.STRING)
 @Column(nullable = false)
 private PriceTier tier;

 @Column(precision = 15, scale = 2, nullable = false)
 private BigDecimal price;

 @Column(name = "cost_price", precision = 15, scale = 2)
 private BigDecimal costPrice;

 @Column(name = "updated_at")
 @Builder.Default
 private LocalDateTime updatedAt = LocalDateTime.now();

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "updated_by")
 private User updatedBy;
}
