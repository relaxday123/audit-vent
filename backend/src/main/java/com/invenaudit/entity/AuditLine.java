package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "audit_lines")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class AuditLine {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "audit_session_id", nullable = false)
    private AuditSession auditSession;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Column(name = "system_qty", nullable = false, precision = 15, scale = 3)
    private BigDecimal systemQty;

    @Column(name = "actual_qty", precision = 15, scale = 3)
    private BigDecimal actualQty;

    @Column(precision = 15, scale = 3)
    private BigDecimal difference;

    @Column(columnDefinition = "TEXT")
    private String note;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "counted_by")
    private User countedBy;

    @Column(name = "counted_at")
    private LocalDateTime countedAt;

    @PrePersist
    @PreUpdate
    protected void calculateDifference() {
        if (actualQty != null && systemQty != null) {
            this.difference = actualQty.subtract(systemQty);
        }
    }
}
