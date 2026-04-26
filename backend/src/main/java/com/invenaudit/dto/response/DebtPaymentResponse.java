package com.invenaudit.dto.response;

import com.invenaudit.entity.DebtPayment;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data @Builder
public class DebtPaymentResponse {
 private Long id;
 private Long customerId;
 private Long orderId;
 private BigDecimal amount;
 private String note;
 private LocalDateTime paidAt;
 private String createdByName;

 public static DebtPaymentResponse from(DebtPayment dp) {
 return DebtPaymentResponse.builder()
 .id(dp.getId())
 .customerId(dp.getCustomer().getId())
 .orderId(dp.getOrder() != null ? dp.getOrder().getId() : null)
 .amount(dp.getAmount())
 .note(dp.getNote())
 .paidAt(dp.getPaidAt())
 .createdByName(dp.getCreatedBy().getFullName())
 .build();
 }
}
