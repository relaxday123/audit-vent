package com.invenaudit.dto.response;

import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;

@Data @Builder
public class InventoryReportItem {
    private String productName;
    private String productBarcode;
    private String productSku;
    private String categoryName;
    private String warehouseName;
    private String locationCode;
    private BigDecimal quantity;
    private String unit;
    private BigDecimal costPrice;
    private BigDecimal totalValue;
    private BigDecimal minStockQty;
    private boolean belowMinimum;
}
