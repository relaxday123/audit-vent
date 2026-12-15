package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Data @Builder
public class PayrollDetailsResponse {
    private Long payrollId;
    private Long userId;
    private String fullName;
    private LocalDate periodStart;
    private LocalDate periodEnd;
    private BigDecimal totalSalary;
    private String status;
    private String transferStatus;
    private LocalDateTime transferredAt;
    private String transferReference;
    private List<PayrollCommissionDetailResponse> orders;
    private BigDecimal totalRevenue;
    private BigDecimal totalCommission;
}
