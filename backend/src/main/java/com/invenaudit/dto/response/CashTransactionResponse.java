package com.invenaudit.dto.response;

import com.invenaudit.entity.CashTransaction;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data @Builder
public class CashTransactionResponse {
 private Long id;
 private String transactionType;
 private BigDecimal amount;
 private String description;
 private LocalDate transactionDate;
 private String createdByName;
 private String referenceType;

 public static CashTransactionResponse from(CashTransaction ct) {
 return CashTransactionResponse.builder()
 .id(ct.getId())
 .transactionType(ct.getTransactionType().name())
 .amount(ct.getAmount())
 .description(ct.getDescription())
 .transactionDate(ct.getTransactionDate())
 .createdByName(ct.getCreatedBy().getFullName())
 .referenceType(ct.getReferenceType())
 .build();
 }
}
