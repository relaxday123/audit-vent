package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "payroll_records", uniqueConstraints = {
        @UniqueConstraint(name = "uk_payroll_tenant_user_period", columnNames = {"tenant_id", "user_id", "period_start", "period_end"})
}, indexes = {
        @Index(name = "idx_payroll_user_period", columnList = "user_id, period_start, period_end"),
        @Index(name = "idx_payroll_tenant_period", columnList = "tenant_id, period_start"),
        @Index(name = "idx_payroll_status", columnList = "tenant_id, status")
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class PayrollRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "external_id", nullable = false, unique = true, updatable = false)
    @Builder.Default
    private UUID externalId = UUID.randomUUID();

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

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    @Builder.Default
    private PayrollStatus status = PayrollStatus.DRAFT;

    @Column(columnDefinition = "TEXT")
    private String note;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "calculated_by", nullable = false)
    private User calculatedBy;

    @Column(name = "calculated_at", nullable = false)
    @Builder.Default
    private LocalDateTime calculatedAt = LocalDateTime.now();

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "confirmed_by")
    private User confirmedBy;

    @Column(name = "confirmed_at")
    private LocalDateTime confirmedAt;

    @Enumerated(EnumType.STRING)
    @Column(name = "transfer_status", length = 20)
    @Builder.Default
    private PayrollTransferStatus transferStatus = PayrollTransferStatus.PENDING;

    @Column(name = "transfer_bank_code", length = 20)
    private String transferBankCode;

    @Column(name = "transfer_bank_bin", length = 20)
    private String transferBankBin;

    @Column(name = "transfer_bank_name", length = 120)
    private String transferBankName;

    @Column(name = "transfer_account_number", length = 30)
    private String transferAccountNumber;

    @Column(name = "transfer_account_name", length = 80)
    private String transferAccountName;

    @Column(name = "transfer_content", length = 50)
    private String transferContent;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "transferred_by")
    private User transferredBy;

    @Column(name = "transferred_at")
    private LocalDateTime transferredAt;

    @Column(name = "transfer_reference", length = 100)
    private String transferReference;

    @Column(name = "transfer_note", columnDefinition = "TEXT")
    private String transferNote;
}
