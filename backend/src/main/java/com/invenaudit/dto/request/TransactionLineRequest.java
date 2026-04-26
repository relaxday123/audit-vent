package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class TransactionLineRequest {
    @NotNull(message = "Sản phẩm là thông tin bắt buộc.")
    private Long productId;
    @NotNull(message = "Số lượng là thông tin bắt buộc.")
    @Positive(message = "Số lượng phải lớn hơn 0.")
    private BigDecimal quantity;
    @NotNull(message = "Đơn vị là thông tin bắt buộc.")
    private String unit;
    private BigDecimal unitCost;
    private Long locationId;
    private String note;
}
