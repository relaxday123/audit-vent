package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class CashTransactionRequest {
 @NotBlank(message = "Loại giao dịch là thông tin bắt buộc.")
 private String transactionType; // RECEIPT, PAYMENT
 @NotNull(message = "Số tiền là thông tin bắt buộc.")
 private BigDecimal amount;
 private String description;
 private LocalDate transactionDate;
}
