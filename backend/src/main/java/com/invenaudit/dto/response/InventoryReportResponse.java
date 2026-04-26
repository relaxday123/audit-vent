package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.util.List;

@Data @Builder
public class InventoryReportResponse {
    private int totalProducts;
    private BigDecimal totalValue;
    private int lowStockCount;
    private List<InventoryReportItem> items;
}
