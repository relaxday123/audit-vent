package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "salary_configs")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class SalaryConfig {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "user_id", nullable = false, unique = true)
 private User user;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "tenant_id", nullable = false)
 private Tenant tenant;

 @Column(name = "base_salary", precision = 15, scale = 2)
 @Builder.Default
 private BigDecimal baseSalary = BigDecimal.ZERO;

 @Column(name = "updated_at")
 @Builder.Default
 private LocalDateTime updatedAt = LocalDateTime.now();
}
