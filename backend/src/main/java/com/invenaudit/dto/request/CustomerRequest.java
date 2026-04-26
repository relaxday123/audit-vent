package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class CustomerRequest {
 @NotBlank(message = "Tên khách hàng là thông tin bắt buộc.")
 private String name;
 private String phone;
 private String email;
 private String address;
 private BigDecimal debtLimit;
}
