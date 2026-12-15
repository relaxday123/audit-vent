package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.UUID;

@Data @Builder
public class SalaryConfigResponse {
    private Long userId;
    private UUID userExternalId;
    private String fullName;
    private BigDecimal baseSalary;
    private BigDecimal commissionRate;
    private LocalDate effectiveDate;
    private LocalDateTime updatedAt;
    private String bankCode;
    private String bankBin;
    private String bankName;
    private String bankAccountNumber;
    private String bankAccountName;
}
