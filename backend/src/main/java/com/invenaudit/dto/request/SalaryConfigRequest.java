package com.invenaudit.dto.request;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class SalaryConfigRequest {
    @NotNull(message = "Lương cứng là thông tin bắt buộc.")
    @DecimalMin(value = "0.00", message = "Lương cứng không được âm.")
    private BigDecimal baseSalary;

    @NotNull(message = "Tỷ lệ hoa hồng là thông tin bắt buộc.")
    @DecimalMin(value = "0.0000", message = "Tỷ lệ hoa hồng không được âm.")
    @DecimalMax(value = "1.0000", message = "Tỷ lệ hoa hồng không được vượt quá 100%.")
    private BigDecimal commissionRate;

    @NotNull(message = "Ngày áp dụng là thông tin bắt buộc.")
    private LocalDate effectiveDate;

    private String bankCode;
    private String bankBin;
    private String bankName;
    private String bankAccountNumber;
    private String bankAccountName;
}
