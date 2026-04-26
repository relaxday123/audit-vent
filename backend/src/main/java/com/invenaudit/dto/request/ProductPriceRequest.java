package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class ProductPriceRequest {
 @NotNull
 private String tier; // RETAIL, WHOLESALE, BULK
 @NotNull
 private BigDecimal price;
 private BigDecimal costPrice;
}
