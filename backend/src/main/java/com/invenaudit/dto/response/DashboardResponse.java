package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.util.List;

@Data @Builder
public class DashboardResponse {
 private BigDecimal todayRevenue;
 private BigDecimal totalOutstandingDebt;
 private Long lowStockCount;
 private Long todaySalesCount;
 private BigDecimal todayReceipts;
 private BigDecimal todayPayments;
 private BigDecimal netCashFlow;
}
