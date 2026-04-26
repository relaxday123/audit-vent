package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class ProductRequest {
    private String barcode;
    private String sku;
    @NotBlank(message = "Tên sản phẩm là thông tin bắt buộc.")
    private String name;
    private String description;
    @NotBlank(message = "Đơn vị cơ bản là thông tin bắt buộc.")
    private String baseUnit;
    private BigDecimal costPrice;
    private BigDecimal salePrice;
    private BigDecimal minStockQty;
    private Long categoryId;
    private String imageUrl;
}
