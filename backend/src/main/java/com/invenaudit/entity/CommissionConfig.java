package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "commission_configs")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class CommissionConfig {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "user_id", nullable = false, unique = true)
 private User user;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "tenant_id", nullable = false)
 private Tenant tenant;

 @Column(name = "commission_rate", precision = 5, scale = 4)
 @Builder.Default
 private BigDecimal commissionRate = BigDecimal.ZERO;

 @Column(name = "updated_at")
 @Builder.Default
 private LocalDateTime updatedAt = LocalDateTime.now();
}
