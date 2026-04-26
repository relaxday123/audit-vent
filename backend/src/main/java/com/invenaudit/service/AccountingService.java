package com.invenaudit.service;

import com.invenaudit.dto.request.CashTransactionRequest;
import com.invenaudit.dto.response.CashTransactionResponse;
import com.invenaudit.dto.response.CashbookResponse;
import com.invenaudit.entity.*;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AccountingService {

 private final CashTransactionRepository cashTxRepository;
 private final AuditLogRepository auditLogRepository;

 @Transactional
 public CashTransactionResponse createTransaction(CashTransactionRequest request, User currentUser) {
 CashTxnType type;
 try {
 type = CashTxnType.valueOf(request.getTransactionType().toUpperCase());
 } catch (IllegalArgumentException e) {
 throw new BadRequestException("Invalid transaction type. Must be RECEIPT or PAYMENT.");
 }
 CashTransaction tx = CashTransaction.builder()
 .tenant(currentUser.getTenant())
 .transactionType(type)
 .amount(request.getAmount())
 .description(request.getDescription())
 .transactionDate(request.getTransactionDate() != null ? request.getTransactionDate() : LocalDate.now())
 .createdBy(currentUser)
 .build();
 CashTransaction saved = cashTxRepository.save(tx);

 auditLogRepository.save(AuditLog.builder()
 .tenantId(currentUser.getTenant().getId())
 .userId(currentUser.getId())
 .action("CREATE_" + type.name())
 .entityType("cash_transactions")
 .entityId(saved.getId())
 .newValue(type.name() + ": " + request.getAmount())
 .build());

 return CashTransactionResponse.from(saved);
 }

 @Transactional(readOnly = true)
 public Page<CashTransactionResponse> getCashbook(Long tenantId, LocalDate start, LocalDate end, Pageable pageable) {
 return cashTxRepository
 .findByTenantIdAndTransactionDateBetweenOrderByTransactionDateDesc(tenantId, start, end, pageable)
 .map(CashTransactionResponse::from);
 }

 @Transactional(readOnly = true)
 public CashbookResponse getCashbookSummary(Long tenantId, LocalDate start, LocalDate end) {
 BigDecimal receipts = cashTxRepository.sumAmountByTenantAndTypeAndDateRange(
 tenantId, CashTxnType.RECEIPT, start, end);
 BigDecimal payments = cashTxRepository.sumAmountByTenantAndTypeAndDateRange(
 tenantId, CashTxnType.PAYMENT, start, end);
 BigDecimal net = receipts.subtract(payments);
 return CashbookResponse.builder()
 .totalReceipts(receipts)
 .totalPayments(payments)
 .netBalance(net)
 .build();
 }
}
