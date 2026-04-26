package com.invenaudit.dto.response;

import com.invenaudit.entity.InventoryItem;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;

@Data @Builder
public class InventoryResponse {
    private String productName;
    private String productBarcode;
    private String productSku;
    private String warehouseName;
    private String locationCode;
    private BigDecimal quantity;
    private String unit;

    public static InventoryResponse from(InventoryItem item) {
        return InventoryResponse.builder()
                .productName(item.getProduct().getName())
                .productBarcode(item.getProduct().getBarcode())
                .productSku(item.getProduct().getSku())
                .warehouseName(item.getWarehouse().getName())
                .locationCode(item.getLocation() != null ? item.getLocation().getCode() : null)
                .quantity(item.getQuantity())
                .unit(item.getUnit())
                .build();
    }
}
