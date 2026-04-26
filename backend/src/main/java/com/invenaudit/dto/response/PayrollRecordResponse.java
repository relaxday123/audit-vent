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
 private String userName;
 private LocalDate periodStart;
 private LocalDate periodEnd;
 private BigDecimal baseSalary;
 private BigDecimal totalRevenue;
 private BigDecimal commissionRate;
 private BigDecimal commissionAmount;
 private BigDecimal totalSalary;
 private String confirmedByName;
 private LocalDateTime confirmedAt;
 private Boolean isConfirmed;

 public static PayrollRecordResponse from(PayrollRecord pr) {
 return PayrollRecordResponse.builder()
 .id(pr.getId())
 .userName(pr.getUser().getFullName())
 .periodStart(pr.getPeriodStart())
 .periodEnd(pr.getPeriodEnd())
 .baseSalary(pr.getBaseSalary())
 .totalRevenue(pr.getTotalRevenue())
 .commissionRate(pr.getCommissionRate())
 .commissionAmount(pr.getCommissionAmount())
 .totalSalary(pr.getTotalSalary())
 .confirmedByName(pr.getConfirmedBy() != null ? pr.getConfirmedBy().getFullName() : null)
 .confirmedAt(pr.getConfirmedAt())
 .isConfirmed(pr.getConfirmedBy() != null)
 .build();
 }
}
