package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data @Builder
public class PayrollCommissionDetailResponse {
    private Long orderId;
    private LocalDate orderDate;
    private LocalDateTime paidAt;
    private BigDecimal grossAmount;
    private BigDecimal returnAmount;
    private BigDecimal netAmount;
    private BigDecimal commissionRate;
    private BigDecimal commissionEarned;
}
