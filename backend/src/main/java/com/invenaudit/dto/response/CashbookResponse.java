package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;

@Data @Builder
public class CashbookResponse {
 private BigDecimal totalReceipts;
 private BigDecimal totalPayments;
 private BigDecimal netBalance;
 private BigDecimal openingBalance;
 private BigDecimal closingBalance;
}
