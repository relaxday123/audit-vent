package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class DebtPaymentRequest {
 @NotNull(message = "Khách hàng là thông tin bắt buộc.")
 private Long customerId;
 @NotNull(message = "Số tiền là thông tin bắt buộc.")
 private BigDecimal amount;
 private String note;
 private Long orderId;
}
