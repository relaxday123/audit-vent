package com.invenaudit.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Data
public class OrderRequest {
 private Long customerId;
 private BigDecimal discountAmount;
 private BigDecimal paidAmount;
 private String note;
 @NotEmpty(message = "Vui lòng chọn ít nhất một mặt hàng.")
 @Valid
 private List<OrderItemRequest> items;

 @Data
 public static class OrderItemRequest {
 @NotNull(message = "Sản phẩm là thông tin bắt buộc.")
 private Long productId;
 @NotNull(message = "Bậc giá là thông tin bắt buộc.")
 private String priceTier;
 @NotNull(message = "Đơn giá là thông tin bắt buộc.")
 private BigDecimal unitPrice;
 @NotNull(message = "Số lượng là thông tin bắt buộc.")
 private BigDecimal quantity;
 private BigDecimal discount;
 }
}
