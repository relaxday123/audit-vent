package com.invenaudit.dto.response;

import com.invenaudit.entity.ProductPrice;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;

@Data @Builder
public class ProductPriceResponse {
 private Long id;
 private String tier;
 private BigDecimal price;
 private BigDecimal costPrice;

 public static ProductPriceResponse from(ProductPrice pp) {
 return ProductPriceResponse.builder()
 .id(pp.getId())
 .tier(pp.getTier().name())
 .price(pp.getPrice())
 .costPrice(pp.getCostPrice())
 .build();
 }
}
