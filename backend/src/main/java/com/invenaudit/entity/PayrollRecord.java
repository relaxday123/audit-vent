package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "payroll_records")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class PayrollRecord {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "tenant_id", nullable = false)
 private Tenant tenant;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "user_id", nullable = false)
 private User user;

 @Column(name = "period_start", nullable = false)
 private LocalDate periodStart;

 @Column(name = "period_end", nullable = false)
 private LocalDate periodEnd;

 @Column(name = "base_salary", precision = 15, scale = 2, nullable = false)
 private BigDecimal baseSalary;

 @Column(name = "total_revenue", precision = 15, scale = 2, nullable = false)
 private BigDecimal totalRevenue;

 @Column(name = "commission_rate", precision = 5, scale = 4, nullable = false)
 private BigDecimal commissionRate;

 @Column(name = "commission_amount", precision = 15, scale = 2, nullable = false)
 private BigDecimal commissionAmount;

 @Column(name = "total_salary", precision = 15, scale = 2, nullable = false)
 private BigDecimal totalSalary;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "confirmed_by")
 private User confirmedBy;

 @Column(name = "confirmed_at")
 private LocalDateTime confirmedAt;

 @Column(name = "created_at")
 @Builder.Default
 private LocalDateTime createdAt = LocalDateTime.now();
}
