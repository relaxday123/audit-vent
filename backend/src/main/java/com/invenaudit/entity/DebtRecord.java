package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "debt_records")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class DebtRecord {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "customer_id", nullable = false)
 private Customer customer;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "tenant_id", nullable = false)
 private Tenant tenant;

 @Column(name = "total_debt", precision = 15, scale = 2)
 @Builder.Default
 private BigDecimal totalDebt = BigDecimal.ZERO;

 @Column(name = "updated_at")
 @Builder.Default
 private LocalDateTime updatedAt = LocalDateTime.now();
}
