package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "cash_transactions", indexes = {
 @Index(name = "idx_cash_tenant_date", columnList = "tenant_id, transaction_date")
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class CashTransaction {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "tenant_id", nullable = false)
 private Tenant tenant;

 @Enumerated(EnumType.STRING)
 @Column(name = "transaction_type", nullable = false)
 private CashTxnType transactionType;

 @Column(precision = 15, scale = 2, nullable = false)
 private BigDecimal amount;

 @Column(columnDefinition = "TEXT")
 private String description;

 @Column(name = "reference_id")
 private Long referenceId;

 @Column(name = "reference_type", length = 50)
 private String referenceType;

 @Column(name = "transaction_date")
 @Builder.Default
 private LocalDate transactionDate = LocalDate.now();

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "created_by", nullable = false)
 private User createdBy;

 @Column(name = "created_at")
 @Builder.Default
 private LocalDateTime createdAt = LocalDateTime.now();
}
