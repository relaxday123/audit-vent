package com.invenaudit.dto.response;

import com.invenaudit.entity.Customer;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Data @Builder
public class CustomerResponse {
 private UUID id;
 private String name;
 private String phone;
 private String email;
 private String address;
 private BigDecimal debtLimit;
 private Boolean isActive;
 private LocalDateTime createdAt;
 private BigDecimal currentDebt;
 private Double debtWarningPercent;

 public static CustomerResponse from(Customer c) {
 return CustomerResponse.builder()
 .id(c.getExternalId())
 .name(c.getName())
 .phone(c.getPhone())
 .email(c.getEmail())
 .address(c.getAddress())
 .debtLimit(c.getDebtLimit())
 .isActive(c.getIsActive())
 .createdAt(c.getCreatedAt())
 .build();
 }

 public CustomerResponse withDebt(BigDecimal currentDebt) {
 this.currentDebt = currentDebt;
 if (debtLimit != null && debtLimit.compareTo(BigDecimal.ZERO) > 0) {
 this.debtWarningPercent = currentDebt
 .divide(debtLimit, 4, java.math.RoundingMode.HALF_UP)
 .multiply(BigDecimal.valueOf(100)).doubleValue();
 }
 return this;
 }
}
