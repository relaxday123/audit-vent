package com.invenaudit.service;

import com.invenaudit.dto.request.DebtPaymentRequest;
import com.invenaudit.dto.response.CustomerDebtResponse;
import com.invenaudit.dto.response.DebtPaymentResponse;
import com.invenaudit.entity.*;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class DebtService {

 private final DebtRecordRepository debtRecordRepository;
 private final DebtPaymentRepository debtPaymentRepository;
 private final CustomerRepository customerRepository;
 private final CashTransactionRepository cashTransactionRepository;
 private final AuditLogRepository auditLogRepository;

 @Transactional(readOnly = true)
 public List<CustomerDebtResponse> getAllDebts(Long tenantId) {
 return customerRepository.findByTenantIdAndIsDeletedFalse(tenantId).stream()
 .map(c -> {
 DebtRecord dr = debtRecordRepository.findByCustomerId(c.getId()).orElse(null);
 BigDecimal debt = dr != null ? dr.getTotalDebt() : BigDecimal.ZERO;
 return CustomerDebtResponse.builder()
 .externalId(c.getExternalId())
 .name(c.getName())
  .phone(c.getPhone())
 .debtLimit(c.getDebtLimit())
 .totalDebt(debt)
 .build();
 })
 .filter(r -> r.getTotalDebt().compareTo(BigDecimal.ZERO) > 0)
 .collect(Collectors.toList());
 }

  @Transactional(readOnly = true)
 public Page<DebtPaymentResponse> getPaymentHistory(Long customerId, Pageable pageable) {
 return debtPaymentRepository.findByCustomerIdOrderByPaidAtDesc(customerId, pageable)
 .map(DebtPaymentResponse::from);
 }

 @Transactional
 public DebtPaymentResponse recordPayment(DebtPaymentRequest request, User currentUser) {
 Customer c = customerRepository.findById(request.getCustomerId())
 .orElseThrow(() -> new ResourceNotFoundException("Customer not found"));
 DebtRecord dr = debtRecordRepository.findByCustomerId(c.getId())
 .orElseThrow(() -> new BadRequestException("No debt record found for customer"));
 if (request.getAmount() == null || request.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
 throw new BadRequestException("Payment amount must be greater than zero");
 }
 if (request.getAmount().compareTo(dr.getTotalDebt()) > 0) {
 throw new BadRequestException("Payment amount exceeds outstanding debt of " + dr.getTotalDebt());
 }
 DebtPayment payment = DebtPayment.builder()
 .customer(c)
 .amount(request.getAmount())
 .note(request.getNote())
 .createdBy(currentUser)
 .build();
 DebtPayment saved = debtPaymentRepository.save(payment);

 // Reduce debt
 BigDecimal oldDebt = dr.getTotalDebt();
 dr.setTotalDebt(dr.getTotalDebt().subtract(request.getAmount()));
 debtRecordRepository.save(dr);

 // Record cash receipt
 cashTransactionRepository.save(CashTransaction.builder()
 .tenant(currentUser.getTenant())
 .transactionType(CashTxnType.RECEIPT)
 .amount(request.getAmount())
 .description("Debt payment from " + c.getName()
 + (request.getNote() != null ? ": " + request.getNote() : ""))
 .referenceId(saved.getId())
 .referenceType("DEBT_PAYMENT")
 .createdBy(currentUser)
 .build());

 auditLogRepository.save(AuditLog.builder()
 .tenantId(currentUser.getTenant().getId())
 .userId(currentUser.getId())
 .action("DEBT_PAYMENT")
 .entityType("debt_payments")
 .entityId(saved.getId())
 .oldValue(oldDebt.toString())
 .newValue(dr.getTotalDebt().toString())
 .build());

 return DebtPaymentResponse.from(saved);
 }
}
