package com.invenaudit.service;

import com.invenaudit.dto.request.PayrollCalculateRequest;
import com.invenaudit.dto.response.PayrollRecordResponse;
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
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

@Service
@RequiredArgsConstructor
public class PayrollService {

 private final PayrollRecordRepository payrollRecordRepository;
 private final SalaryConfigRepository salaryConfigRepository;
 private final CommissionConfigRepository commissionConfigRepository;
 private final OrderRepository orderRepository;
 private final UserRepository userRepository;
 private final AuditLogRepository auditLogRepository;

 @Transactional
 public PayrollRecordResponse calculatePayroll(PayrollCalculateRequest request, User currentUser) {
 User employee = userRepository.findById(request.getUserId())
 .orElseThrow(() -> new ResourceNotFoundException("User not found"));

 SalaryConfig salaryCfg = salaryConfigRepository.findByUserId(employee.getId())
 .orElse(SalaryConfig.builder()
 .user(employee)
 .tenant(employee.getTenant())
 .baseSalary(BigDecimal.ZERO)
 .build());

 CommissionConfig commCfg = commissionConfigRepository.findByUserId(employee.getId())
 .orElse(CommissionConfig.builder()
 .user(employee)
 .tenant(employee.getTenant())
 .commissionRate(BigDecimal.ZERO)
 .build());

 // Sum PAID + PARTIAL orders in period (rule PA-03: commission only on paid revenue)
 BigDecimal totalRevenue = orderRepository.sumTotalAmountByUserAndPeriod(
 employee.getId(),
 request.getPeriodStart().atStartOfDay(),
 request.getPeriodEnd().atTime(23, 59, 59));

 BigDecimal commissionAmount = totalRevenue.multiply(commCfg.getCommissionRate());
 BigDecimal totalSalary = salaryCfg.getBaseSalary().add(commissionAmount);

 PayrollRecord record = PayrollRecord.builder()
 .tenant(employee.getTenant())
 .user(employee)
 .periodStart(request.getPeriodStart())
 .periodEnd(request.getPeriodEnd())
 .baseSalary(salaryCfg.getBaseSalary())
 .totalRevenue(totalRevenue)
 .commissionRate(commCfg.getCommissionRate())
 .commissionAmount(commissionAmount)
 .totalSalary(totalSalary)
 .build();
 PayrollRecord saved = payrollRecordRepository.save(record);

 auditLogRepository.save(AuditLog.builder()
 .tenantId(employee.getTenant().getId())
 .userId(currentUser.getId())
 .action("CALCULATE_PAYROLL")
 .entityType("payroll_records")
 .entityId(saved.getId())
 .newValue(employee.getFullName() + ": " + totalSalary)
 .build());

 return PayrollRecordResponse.from(saved);
 }

 @Transactional(readOnly = true)
 public Page<PayrollRecordResponse> getPayrolls(Long tenantId, Long userId,
 boolean isSalesRole, Pageable pageable) {
 Page<PayrollRecord> records;
 if (isSalesRole && userId != null) {
 records = payrollRecordRepository.findByUserIdOrderByPeriodEndDesc(userId, pageable);
 } else {
 records = payrollRecordRepository.findByTenantIdOrderByPeriodEndDesc(tenantId, pageable);
 }
 return records.map(PayrollRecordResponse::from);
 }

 @Transactional
 public PayrollRecordResponse setSalaryConfig(Long userId, BigDecimal baseSalary, User currentUser) {
 User employee = userRepository.findById(userId)
 .orElseThrow(() -> new ResourceNotFoundException("User not found"));
 SalaryConfig cfg = salaryConfigRepository.findByUserId(userId)
 .orElse(SalaryConfig.builder().user(employee).tenant(employee.getTenant()).build());
 cfg.setBaseSalary(baseSalary);
 salaryConfigRepository.save(cfg);
 return null; // Just save, no payroll record needed here
 }

 @Transactional
 public PayrollRecordResponse setCommissionConfig(Long userId, BigDecimal rate, User currentUser) {
 User employee = userRepository.findById(userId)
 .orElseThrow(() -> new ResourceNotFoundException("User not found"));
 CommissionConfig cfg = commissionConfigRepository.findByUserId(userId)
 .orElse(CommissionConfig.builder().user(employee).tenant(employee.getTenant()).build());
 cfg.setCommissionRate(rate);
 commissionConfigRepository.save(cfg);
 return null;
 }

 @Transactional
 public PayrollRecordResponse confirmPayroll(Long recordId, User currentUser) {
 PayrollRecord r = payrollRecordRepository.findById(recordId)
 .orElseThrow(() -> new ResourceNotFoundException("Payroll record not found"));
 if (r.getConfirmedBy() != null) {
 throw new BadRequestException("Payroll already confirmed");
 }
 r.setConfirmedBy(currentUser);
 r.setConfirmedAt(LocalDateTime.now());
 return PayrollRecordResponse.from(payrollRecordRepository.save(r));
 }
}
