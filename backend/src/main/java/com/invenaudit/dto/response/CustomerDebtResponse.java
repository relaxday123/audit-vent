package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.util.UUID;

@Data @Builder
public class CustomerDebtResponse {
 private UUID externalId;
 private String name;
 private String phone;
 private BigDecimal debtLimit;
 private BigDecimal totalDebt;
}
