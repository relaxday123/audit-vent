package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;

@Entity
@Table(name = "product_units", uniqueConstraints = {
    @UniqueConstraint(columnNames = {"product_id", "unit_name"})
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class ProductUnit {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Column(name = "unit_name", nullable = false, length = 50)
    private String unitName;

    @Column(name = "conversion_rate", nullable = false, precision = 15, scale = 6)
    private BigDecimal conversionRate;

    @Column(length = 100)
    private String barcode;
}
