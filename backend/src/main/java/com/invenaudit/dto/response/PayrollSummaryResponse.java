package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;

@Data @Builder
public class PayrollSummaryResponse {
    private int totalEmployees;
    private BigDecimal totalCommission;
    private BigDecimal totalSalaryPayable;
}
