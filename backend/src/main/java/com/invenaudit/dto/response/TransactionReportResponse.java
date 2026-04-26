package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Data @Builder
public class TransactionReportResponse {
    private LocalDate fromDate;
    private LocalDate toDate;
    private int totalStockIn;
    private int totalStockOut;
    private BigDecimal totalStockInValue;
    private BigDecimal totalStockOutValue;
    private List<TransactionReportItem> items;

    @Data @Builder
    public static class TransactionReportItem {
        private String referenceNo;
        private String transactionType;
        private String status;
        private String warehouseName;
        private String supplierName;
        private LocalDate transactionDate;
        private String createdByName;
        private int lineCount;
        private BigDecimal totalValue;
    }
}
