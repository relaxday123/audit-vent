package com.invenaudit.dto.response;

import com.invenaudit.entity.PayrollRecord;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data @Builder
public class PayrollRecordResponse {
    private Long id;
    private Long userId;
    private String userName;
    private LocalDate periodStart;
    private LocalDate periodEnd;
    private BigDecimal baseSalary;
    private BigDecimal totalRevenue;
    private BigDecimal commissionRate;
    private BigDecimal commissionAmount;
    private BigDecimal totalSalary;
    private String status;
    private Integer orderCount;
    private String confirmedByName;
    private LocalDateTime confirmedAt;
    private Boolean isConfirmed;
    private String transferStatus;
    private LocalDateTime transferredAt;
    private String transferReference;

    public static PayrollRecordResponse from(PayrollRecord pr) {
        return from(pr, null);
    }

    public static PayrollRecordResponse from(PayrollRecord pr, Integer orderCount) {
        return PayrollRecordResponse.builder()
                .id(pr.getId())
                .userId(pr.getUser().getId())
                .userName(pr.getUser().getFullName())
                .periodStart(pr.getPeriodStart())
                .periodEnd(pr.getPeriodEnd())
                .baseSalary(pr.getBaseSalary())
                .totalRevenue(pr.getTotalRevenue())
                .commissionRate(pr.getCommissionRate())
                .commissionAmount(pr.getCommissionAmount())
                .totalSalary(pr.getTotalSalary())
                .status(pr.getStatus().name())
                .orderCount(orderCount)
                .confirmedByName(pr.getConfirmedBy() != null ? pr.getConfirmedBy().getFullName() : null)
                .confirmedAt(pr.getConfirmedAt())
                .isConfirmed(pr.getStatus().name().equals("CONFIRMED"))
                .transferStatus(pr.getTransferStatus().name())
                .transferredAt(pr.getTransferredAt())
                .transferReference(pr.getTransferReference())
                .build();
    }
}
