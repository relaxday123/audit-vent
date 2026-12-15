package com.invenaudit.service;

import com.invenaudit.dto.request.PayrollCalculateRequest;
import com.invenaudit.dto.request.MarkPayrollTransferredRequest;
import com.invenaudit.dto.request.SalaryConfigRequest;
import com.invenaudit.dto.response.*;
import com.invenaudit.entity.*;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ConflictException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.Normalizer;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.Comparator;
import java.util.List;

@Service
@RequiredArgsConstructor
public class PayrollService {

    private static final String ROLE_SALES = "SALES";

    private final PayrollRecordRepository payrollRecordRepository;
    private final PayrollCommissionDetailRepository detailRepository;
    private final SalaryConfigRepository salaryConfigRepository;
    private final CommissionConfigRepository commissionConfigRepository;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;
    private final AuditLogRepository auditLogRepository;

    @Transactional
    public PayrollPreviewResponse calculatePayroll(PayrollCalculateRequest request, User currentUser) {
        validatePeriod(request.getPeriodStart(), request.getPeriodEnd());
        Long tenantId = currentUser.getTenant().getId();

        List<User> salesUsers = resolveSalesUsers(request, tenantId);
        for (User sales : salesUsers) {
            if (payrollRecordRepository.existsByTenantIdAndUserIdAndPeriodStartAndPeriodEndAndStatus(
                    tenantId, sales.getId(), request.getPeriodStart(), request.getPeriodEnd(), PayrollStatus.CONFIRMED)) {
                throw new ConflictException("PERIOD_ALREADY_CONFIRMED", "Kỳ lương đã được xác nhận cho nhân viên " + sales.getFullName());
            }
        }

        detailRepository.deleteDraftDetailsByPeriod(tenantId, request.getPeriodStart(), request.getPeriodEnd());
        payrollRecordRepository.deleteDraftsByPeriod(tenantId, request.getPeriodStart(), request.getPeriodEnd());

        LocalDateTime start = request.getPeriodStart().atStartOfDay();
        LocalDateTime end = request.getPeriodEnd().atTime(23, 59, 59);
        List<PayrollRecordResponse> items = salesUsers.stream()
                .sorted(Comparator.comparing(User::getFullName))
                .map(sales -> calculateForSales(sales, currentUser, request.getPeriodStart(), request.getPeriodEnd(), start, end))
                .toList();

        BigDecimal totalCommission = items.stream()
                .map(PayrollRecordResponse::getCommissionAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal totalSalary = items.stream()
                .map(PayrollRecordResponse::getTotalSalary)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        auditLogRepository.save(AuditLog.builder()
                .tenantId(tenantId)
                .userId(currentUser.getId())
                .action("PAYROLL_CALCULATED")
                .entityType("payroll_records")
                .entityId(items.stream()
                        .map(PayrollRecordResponse::getId)
                        .filter(id -> id != null)
                        .findFirst()
                        .orElse(0L))
                .newValue("period=" + request.getPeriodStart() + ".." + request.getPeriodEnd() + ", userCount=" + items.size())
                .build());

        return PayrollPreviewResponse.builder()
                .periodStart(request.getPeriodStart())
                .periodEnd(request.getPeriodEnd())
                .generatedAt(LocalDateTime.now())
                .calculatedBy(currentUser.getFullName())
                .items(items)
                .summary(PayrollSummaryResponse.builder()
                        .totalEmployees(items.size())
                        .totalCommission(totalCommission)
                        .totalSalaryPayable(totalSalary)
                        .build())
                .build();
    }

    private PayrollRecordResponse calculateForSales(User sales, User calculator, LocalDate periodStart, LocalDate periodEnd,
                                                    LocalDateTime start, LocalDateTime end) {
        SalaryConfig salaryCfg = salaryConfigRepository
                .findTopByUserIdAndEffectiveDateLessThanEqualOrderByEffectiveDateDesc(sales.getId(), periodStart)
                .orElse(SalaryConfig.builder().user(sales).tenant(sales.getTenant()).baseSalary(BigDecimal.ZERO).build());
        CommissionConfig commCfg = commissionConfigRepository
                .findTopByUserIdAndEffectiveDateLessThanEqualOrderByEffectiveDateDesc(sales.getId(), periodStart)
                .orElse(CommissionConfig.builder().user(sales).tenant(sales.getTenant()).commissionRate(BigDecimal.ZERO).build());

        List<OrderRevenueRow> rows = orderRepository.findPayrollRevenueRows(sales.getTenant().getId(), sales.getId(), start, end);
        BigDecimal totalRevenue = rows.stream()
                .map(OrderRevenueRow::getNetAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal commissionAmount = totalRevenue.multiply(commCfg.getCommissionRate()).setScale(0, RoundingMode.HALF_UP);
        BigDecimal totalSalary = salaryCfg.getBaseSalary().add(commissionAmount);

        PayrollRecord record = payrollRecordRepository.save(PayrollRecord.builder()
                .tenant(sales.getTenant())
                .user(sales)
                .periodStart(periodStart)
                .periodEnd(periodEnd)
                .baseSalary(salaryCfg.getBaseSalary())
                .totalRevenue(totalRevenue)
                .commissionRate(commCfg.getCommissionRate())
                .commissionAmount(commissionAmount)
                .totalSalary(totalSalary)
                .status(PayrollStatus.DRAFT)
                .calculatedBy(calculator)
                .build());

        List<PayrollCommissionDetail> details = rows.stream()
                .map(row -> PayrollCommissionDetail.builder()
                        .payroll(record)
                        .order(Order.builder().id(row.getOrderId()).build())
                        .orderDate(row.getOrderDateTime().toLocalDate())
                        .paidAt(row.getPaidAt())
                        .grossAmount(row.getGrossAmount())
                        .returnAmount(row.getReturnAmount())
                        .netAmount(row.getNetAmount())
                        .commissionRate(commCfg.getCommissionRate())
                        .commissionEarned(row.getNetAmount().multiply(commCfg.getCommissionRate()).setScale(0, RoundingMode.HALF_UP))
                        .build())
                .toList();
        detailRepository.saveAll(details);

        return PayrollRecordResponse.from(record, details.size());
    }

    @Transactional(readOnly = true)
    public Page<PayrollRecordResponse> getPayrolls(Long tenantId, Long userId, boolean isSalesRole, Pageable pageable) {
        Page<PayrollRecord> records = isSalesRole && userId != null
                ? payrollRecordRepository.findByUserIdOrderByPeriodEndDesc(userId, pageable)
                : payrollRecordRepository.findByTenantIdOrderByPeriodEndDesc(tenantId, pageable);
        return records.map(PayrollRecordResponse::from);
    }

    @Transactional(readOnly = true)
    public List<PayrollRecordResponse> getMyPayrolls(Long userId) {
        return payrollRecordRepository.findByUserIdOrderByPeriodEndDesc(userId).stream()
                .map(PayrollRecordResponse::from)
                .toList();
    }

    @Transactional(readOnly = true)
    public PayrollRecordResponse getPayroll(Long payrollId, Long tenantId, Long currentUserId, boolean isSalesRole) {
        PayrollRecord record = getTenantPayroll(payrollId, tenantId);
        ensureCanRead(record, currentUserId, isSalesRole);
        return PayrollRecordResponse.from(record);
    }

    @Transactional(readOnly = true)
    public PayrollDetailsResponse getPayrollDetails(Long payrollId, Long tenantId, Long currentUserId, boolean isSalesRole) {
        PayrollRecord record = getTenantPayroll(payrollId, tenantId);
        ensureCanRead(record, currentUserId, isSalesRole);
        List<PayrollCommissionDetailResponse> orders = detailRepository.findByPayrollIdOrderByPaidAt(payrollId).stream()
                .map(d -> PayrollCommissionDetailResponse.builder()
                        .orderId(d.getOrder().getId())
                        .orderDate(d.getOrderDate())
                        .paidAt(d.getPaidAt())
                        .grossAmount(d.getGrossAmount())
                        .returnAmount(d.getReturnAmount())
                        .netAmount(d.getNetAmount())
                        .commissionRate(d.getCommissionRate())
                        .commissionEarned(d.getCommissionEarned())
                        .build())
                .toList();
        return PayrollDetailsResponse.builder()
                .payrollId(record.getId())
                .userId(record.getUser().getId())
                .fullName(record.getUser().getFullName())
                .periodStart(record.getPeriodStart())
                .periodEnd(record.getPeriodEnd())
                .totalSalary(record.getTotalSalary())
                .status(record.getStatus().name())
                .transferStatus(record.getTransferStatus().name())
                .transferredAt(record.getTransferredAt())
                .transferReference(record.getTransferReference())
                .orders(orders)
                .totalRevenue(record.getTotalRevenue())
                .totalCommission(record.getCommissionAmount())
                .build();
    }

    @Transactional(readOnly = true)
    public List<SalaryConfigResponse> getSalaryConfigs(Long tenantId) {
        List<User> salesUsers = userRepository.findActiveByTenantIdAndRoleName(tenantId, ROLE_SALES);
        return salesUsers.stream().map(this::salaryConfigResponseFor).toList();
    }

    @Transactional(readOnly = true)
    public SalaryConfigResponse getSalaryConfig(Long userId, Long tenantId) {
        User employee = getSalesUser(userId, tenantId);
        return salaryConfigResponseFor(employee);
    }

    @Transactional
    public SalaryConfigResponse setSalaryConfig(Long userId, SalaryConfigRequest request, User currentUser) {
        if (request.getEffectiveDate().isBefore(LocalDate.now())) {
            throw new BadRequestException("INVALID_EFFECTIVE_DATE", "Ngày áp dụng không được là ngày trong quá khứ.");
        }
        User employee = getSalesUser(userId, currentUser.getTenant().getId());
        updateEmployeeBankFields(employee, request);

        SalaryConfig salaryCfg = salaryConfigRepository.findByUserIdAndEffectiveDate(userId, request.getEffectiveDate())
                .orElse(SalaryConfig.builder().user(employee).tenant(employee.getTenant()).effectiveDate(request.getEffectiveDate()).createdBy(currentUser).build());
        BigDecimal oldSalary = salaryCfg.getBaseSalary();
        salaryCfg.setBaseSalary(request.getBaseSalary());
        salaryConfigRepository.save(salaryCfg);

        CommissionConfig commCfg = commissionConfigRepository.findByUserIdAndEffectiveDate(userId, request.getEffectiveDate())
                .orElse(CommissionConfig.builder().user(employee).tenant(employee.getTenant()).effectiveDate(request.getEffectiveDate()).createdBy(currentUser).build());
        BigDecimal oldRate = commCfg.getCommissionRate();
        commCfg.setCommissionRate(request.getCommissionRate());
        commissionConfigRepository.save(commCfg);

        auditLogRepository.save(AuditLog.builder()
                .tenantId(employee.getTenant().getId())
                .userId(currentUser.getId())
                .action("SALARY_CONFIG_UPDATED")
                .entityType("salary_configs")
                .entityId(employee.getId())
                .oldValue("baseSalary=" + oldSalary + ", commissionRate=" + oldRate)
                .newValue("baseSalary=" + request.getBaseSalary() + ", commissionRate=" + request.getCommissionRate())
                .build());

        return salaryConfigResponseFor(employee);
    }

    private void updateEmployeeBankFields(User employee, SalaryConfigRequest request) {
        if (request.getBankCode() != null) {
            employee.setBankCode(normalizeAscii(request.getBankCode()));
        }
        if (request.getBankBin() != null) {
            employee.setBankBin(normalizeAscii(request.getBankBin()));
        }
        if (request.getBankName() != null) {
            employee.setBankName(blankToNull(request.getBankName()));
        }
        if (request.getBankAccountNumber() != null) {
            employee.setBankAccountNumber(blankToNull(request.getBankAccountNumber()));
        }
        if (request.getBankAccountName() != null) {
            employee.setBankAccountName(normalizeAscii(request.getBankAccountName()));
        }
        userRepository.save(employee);
    }

    @Transactional
    public PayrollRecordResponse confirmPayroll(Long recordId, User currentUser) {
        PayrollRecord r = getTenantPayroll(recordId, currentUser.getTenant().getId());
        if (r.getStatus() == PayrollStatus.CONFIRMED) {
            throw new BadRequestException("PAYROLL_ALREADY_CONFIRMED", "Bảng lương đã được xác nhận.");
        }
        r.setStatus(PayrollStatus.CONFIRMED);
        r.setConfirmedBy(currentUser);
        r.setConfirmedAt(LocalDateTime.now());
        snapshotTransferInfo(r);
        PayrollRecord saved = payrollRecordRepository.save(r);
        auditLogRepository.save(AuditLog.builder()
                .tenantId(saved.getTenant().getId())
                .userId(currentUser.getId())
                .action("PAYROLL_CONFIRMED")
                .entityType("payroll_records")
                .entityId(saved.getId())
                .oldValue("status=DRAFT")
                .newValue("status=CONFIRMED, confirmedBy=" + currentUser.getId())
                .build());
        return PayrollRecordResponse.from(saved);
    }

    @Transactional(readOnly = true)
    public PayrollTransferResponse getPayrollTransfer(Long recordId, Long tenantId) {
        PayrollRecord record = getTenantPayroll(recordId, tenantId);
        ensureTransferReady(record);
        ensureTransferSnapshot(record);
        return PayrollTransferResponse.from(record, buildVietQrImageUrl(record), buildVietQrDeeplinkUrl(record, null));
    }

    @Transactional(readOnly = true)
    public PayrollTransferResponse getPayrollTransfer(Long recordId, Long tenantId, String payingBankApp) {
        PayrollRecord record = getTenantPayroll(recordId, tenantId);
        ensureTransferReady(record);
        ensureTransferSnapshot(record);
        return PayrollTransferResponse.from(record, buildVietQrImageUrl(record), buildVietQrDeeplinkUrl(record, payingBankApp));
    }

    @Transactional
    public PayrollTransferResponse markTransferred(Long recordId, MarkPayrollTransferredRequest request, User currentUser) {
        PayrollRecord record = getTenantPayroll(recordId, currentUser.getTenant().getId());
        ensureTransferReady(record);
        ensureTransferSnapshot(record);
        if (record.getTransferStatus() != PayrollTransferStatus.TRANSFERRED) {
            record.setTransferStatus(PayrollTransferStatus.TRANSFERRED);
            record.setTransferredBy(currentUser);
            record.setTransferredAt(LocalDateTime.now());
        }
        record.setTransferReference(blankToNull(request.getReference()));
        record.setTransferNote(blankToNull(request.getNote()));
        PayrollRecord saved = payrollRecordRepository.save(record);

        auditLogRepository.save(AuditLog.builder()
                .tenantId(saved.getTenant().getId())
                .userId(currentUser.getId())
                .action("PAYROLL_TRANSFER_MARKED")
                .entityType("payroll_records")
                .entityId(saved.getId())
                .newValue("status=" + saved.getTransferStatus() + ", reference=" + saved.getTransferReference())
                .build());

        return PayrollTransferResponse.from(saved, buildVietQrImageUrl(saved), buildVietQrDeeplinkUrl(saved, null));
    }

    @Transactional
    public void deleteDraftPayroll(Long recordId, User currentUser) {
        PayrollRecord r = getTenantPayroll(recordId, currentUser.getTenant().getId());
        if (r.getStatus() == PayrollStatus.CONFIRMED) {
            throw new BadRequestException("PAYROLL_ALREADY_CONFIRMED", "Bảng lương đã được xác nhận, không thể xóa.");
        }
        auditLogRepository.save(AuditLog.builder()
                .tenantId(r.getTenant().getId())
                .userId(currentUser.getId())
                .action("PAYROLL_DELETED")
                .entityType("payroll_records")
                .entityId(r.getId())
                .oldValue("payrollId=" + r.getId() + ", userId=" + r.getUser().getId() + ", status=" + r.getStatus())
                .build());
        detailRepository.deleteByPayrollId(r.getId());
        payrollRecordRepository.delete(r);
    }

    private void validatePeriod(LocalDate periodStart, LocalDate periodEnd) {
        if (periodEnd.isBefore(periodStart)) {
            throw new BadRequestException("INVALID_PERIOD_END", "Ngày kết thúc kỳ lương không được trước ngày bắt đầu.");
        }
        if (periodStart.isAfter(LocalDate.now().plusMonths(1))) {
            throw new BadRequestException("INVALID_PERIOD_START", "Ngày bắt đầu kỳ lương không hợp lệ.");
        }
        if (periodEnd.isAfter(LocalDate.now().plusDays(1))) {
            throw new BadRequestException("INVALID_PERIOD_END", "Ngày kết thúc kỳ lương không được vượt quá hôm nay.");
        }
        if (ChronoUnit.DAYS.between(periodStart, periodEnd) > 92) {
            throw new BadRequestException("PERIOD_TOO_LONG", "Kỳ lương tối đa là 92 ngày.");
        }
    }

    private List<User> resolveSalesUsers(PayrollCalculateRequest request, Long tenantId) {
        if (request.getUserIds() == null || request.getUserIds().isEmpty()) {
            return userRepository.findActiveByTenantIdAndRoleName(tenantId, ROLE_SALES);
        }
        return request.getUserIds().stream()
                .map(id -> getSalesUser(id, tenantId))
                .toList();
    }

    private User getSalesUser(Long userId, Long tenantId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("USER_NOT_FOUND", "Không tìm thấy nhân viên."));
        boolean isSales = user.getRoles().stream().anyMatch(r -> ROLE_SALES.equals(r.getName()));
        if (!user.getTenant().getId().equals(tenantId) || !isSales || Boolean.TRUE.equals(user.getIsDeleted())) {
            throw new ResourceNotFoundException("USER_NOT_FOUND", "Không tìm thấy nhân viên bán hàng trong tenant hiện tại.");
        }
        return user;
    }

    private PayrollRecord getTenantPayroll(Long payrollId, Long tenantId) {
        return payrollRecordRepository.findByIdAndTenantId(payrollId, tenantId)
                .orElseThrow(() -> new ResourceNotFoundException("PAYROLL_NOT_FOUND", "Không tìm thấy bảng lương."));
    }

    private void ensureCanRead(PayrollRecord record, Long currentUserId, boolean isSalesRole) {
        if (isSalesRole && !record.getUser().getId().equals(currentUserId)) {
            throw new BadRequestException("INSUFFICIENT_PERMISSION", "Bạn không có quyền xem bảng lương này.");
        }
    }

    private SalaryConfigResponse salaryConfigResponseFor(User employee) {
        SalaryConfig salary = salaryConfigRepository.findTopByUserIdAndEffectiveDateLessThanEqualOrderByEffectiveDateDesc(employee.getId(), LocalDate.now())
                .orElse(null);
        CommissionConfig commission = commissionConfigRepository.findTopByUserIdAndEffectiveDateLessThanEqualOrderByEffectiveDateDesc(employee.getId(), LocalDate.now())
                .orElse(null);
        return SalaryConfigResponse.builder()
                .userId(employee.getId())
                .fullName(employee.getFullName())
                .userExternalId(employee.getExternalId())
                .baseSalary(salary != null ? salary.getBaseSalary() : BigDecimal.ZERO)
                .commissionRate(commission != null ? commission.getCommissionRate() : BigDecimal.ZERO)
                .effectiveDate(salary != null ? salary.getEffectiveDate() : (commission != null ? commission.getEffectiveDate() : null))
                .updatedAt(salary != null ? salary.getUpdatedAt() : (commission != null ? commission.getUpdatedAt() : null))
                .bankCode(employee.getBankCode())
                .bankBin(employee.getBankBin())
                .bankName(employee.getBankName())
                .bankAccountNumber(employee.getBankAccountNumber())
                .bankAccountName(employee.getBankAccountName())
                .build();
    }

    private void snapshotTransferInfo(PayrollRecord record) {
        User employee = record.getUser();
        record.setTransferBankCode(normalizeAscii(employee.getBankCode()));
        record.setTransferBankBin(normalizeAscii(employee.getBankBin()));
        record.setTransferBankName(employee.getBankName());
        record.setTransferAccountNumber(blankToNull(employee.getBankAccountNumber()));
        record.setTransferAccountName(normalizeAscii(employee.getBankAccountName()));
        record.setTransferContent(buildTransferContent(record));
        if (record.getTransferStatus() == null) {
            record.setTransferStatus(PayrollTransferStatus.PENDING);
        }
    }

    private void ensureTransferReady(PayrollRecord record) {
        if (record.getStatus() != PayrollStatus.CONFIRMED) {
            throw new BadRequestException("PAYROLL_NOT_CONFIRMED", "Chỉ có thể chuyển khoản sau khi bảng lương đã được xác nhận.");
        }
        if (record.getTotalSalary().compareTo(BigDecimal.ZERO) <= 0) {
            throw new BadRequestException("NO_TRANSFER_AMOUNT", "Không có số tiền cần chuyển.");
        }
    }

    private void ensureTransferSnapshot(PayrollRecord record) {
        if (blankToNull(record.getTransferAccountNumber()) == null
                || blankToNull(record.getTransferAccountName()) == null
                || (blankToNull(record.getTransferBankCode()) == null && blankToNull(record.getTransferBankBin()) == null)) {
            snapshotTransferInfo(record);
        }
        if (blankToNull(record.getTransferAccountNumber()) == null
                || blankToNull(record.getTransferAccountName()) == null
                || (blankToNull(record.getTransferBankCode()) == null && blankToNull(record.getTransferBankBin()) == null)) {
            throw new BadRequestException("MISSING_BANK_ACCOUNT", "Cần cấu hình tài khoản ngân hàng cho nhân viên này.");
        }
    }

    private String buildTransferContent(PayrollRecord record) {
        return "LUONG " + record.getPeriodStart().getYear()
                + String.format("%02d", record.getPeriodStart().getMonthValue())
                + " PR" + record.getId();
    }

    private String buildVietQrImageUrl(PayrollRecord record) {
        String bank = transferBankIdentifier(record);
        return "https://img.vietqr.io/image/" + encodePath(bank) + "-"
                + encodePath(record.getTransferAccountNumber()) + "-compact2.jpg"
                + "?amount=" + record.getTotalSalary().setScale(0, RoundingMode.HALF_UP).toPlainString()
                + "&addInfo=" + encodeQuery(record.getTransferContent())
                + "&accountName=" + encodeQuery(record.getTransferAccountName());
    }

    private String buildVietQrDeeplinkUrl(PayrollRecord record, String payingBankApp) {
        String app = blankToNull(payingBankApp) == null ? "vcb" : normalizeAscii(payingBankApp).toLowerCase();
        String bank = transferBankIdentifier(record).toLowerCase();
        return "https://dl.vietqr.io/pay?app=" + encodeQuery(app)
                + "&ba=" + encodeQuery(record.getTransferAccountNumber() + "@" + bank)
                + "&am=" + record.getTotalSalary().setScale(0, RoundingMode.HALF_UP).toPlainString()
                + "&tn=" + encodeQuery(record.getTransferContent())
                + "&bn=" + encodeQuery(record.getTransferAccountName());
    }

    private String transferBankIdentifier(PayrollRecord record) {
        String bank = blankToNull(record.getTransferBankBin());
        if (bank == null) {
            bank = blankToNull(record.getTransferBankCode());
        }
        return bank;
    }

    private String normalizeAscii(String value) {
        String trimmed = blankToNull(value);
        if (trimmed == null) {
            return null;
        }
        return Normalizer.normalize(trimmed, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .replace('Đ', 'D')
                .replace('đ', 'd')
                .replaceAll("[^A-Za-z0-9 ]", "")
                .trim()
                .toUpperCase();
    }

    private String blankToNull(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        return value.trim();
    }

    private String encodeQuery(String value) {
        return URLEncoder.encode(value == null ? "" : value, StandardCharsets.UTF_8);
    }

    private String encodePath(String value) {
        return encodeQuery(value).replace("+", "%20");
    }
}
