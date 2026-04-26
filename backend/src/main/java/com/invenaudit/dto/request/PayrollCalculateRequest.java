package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class PayrollCalculateRequest {
 @NotNull(message = "Người dùng là thông tin bắt buộc.")
 private Long userId;
 @NotNull(message = "Ngày bắt đầu là thông tin bắt buộc.")
 private LocalDate periodStart;
 @NotNull(message = "Ngày kết thúc là thông tin bắt buộc.")
 private LocalDate periodEnd;
}
