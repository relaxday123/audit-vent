package com.invenaudit.dto.response;

import com.invenaudit.entity.Product;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.util.UUID;

@Data @Builder
public class ProductResponse {
    private UUID id;
    private String barcode;
    private String sku;
    private String name;
    private String description;
    private String baseUnit;
    private BigDecimal costPrice;
    private BigDecimal salePrice;
    private BigDecimal minStockQty;
    private String categoryName;
    private String imageUrl;
    private Boolean isActive;
    private BigDecimal stockQuantity;

    public static ProductResponse from(Product p) {
        return ProductResponse.builder()
                .id(p.getExternalId())
                .barcode(p.getBarcode())
                .sku(p.getSku())
                .name(p.getName())
                .description(p.getDescription())
                .baseUnit(p.getBaseUnit())
                .costPrice(p.getCostPrice())
                .salePrice(p.getSalePrice())
                .minStockQty(p.getMinStockQty())
                .categoryName(p.getCategory() != null ? p.getCategory().getName() : null)
                .imageUrl(p.getImageUrl())
                .isActive(p.getIsActive())
                .stockQuantity(null)
                .build();
    }

    public ProductResponse withStockQuantity(BigDecimal stockQuantity) {
        this.stockQuantity = stockQuantity;
        return this;
    }
}
