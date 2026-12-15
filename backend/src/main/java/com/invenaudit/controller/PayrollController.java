package com.invenaudit.controller;

import com.invenaudit.dto.request.PayrollCalculateRequest;
import com.invenaudit.dto.request.MarkPayrollTransferredRequest;
import com.invenaudit.dto.request.SalaryConfigRequest;
import com.invenaudit.dto.response.*;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.PayrollService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/payroll")
@RequiredArgsConstructor
public class PayrollController {

    private final PayrollService payrollService;
    private final UserRepository userRepository;

    @GetMapping("/salary-config/{userId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<SalaryConfigResponse> getSalaryConfig(@PathVariable Long userId,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.getSalaryConfig(userId, up.getTenantId()));
    }

    @PutMapping("/salary-config/{userId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<SalaryConfigResponse> updateSalaryConfig(@PathVariable Long userId,
            @Valid @RequestBody SalaryConfigRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.setSalaryConfig(userId, request, currentUser(up)));
    }

    @GetMapping("/salary-config")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT')")
    public ResponseEntity<List<SalaryConfigResponse>> getSalaryConfigs(@AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.getSalaryConfigs(up.getTenantId()));
    }

    @PostMapping("/calculate")
    @PreAuthorize("hasRole('ACCOUNTANT')")
    public ResponseEntity<PayrollPreviewResponse> calculatePayroll(@Valid @RequestBody PayrollCalculateRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.calculatePayroll(request, currentUser(up)));
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT','SALES')")
    public ResponseEntity<Page<PayrollRecordResponse>> getPayrolls(@AuthenticationPrincipal UserPrincipal up,
            @PageableDefault(size = 20, sort = "periodEnd", direction = Sort.Direction.DESC) Pageable pageable) {
        boolean isSales = isSales(up);
        return ResponseEntity.ok(payrollService.getPayrolls(up.getTenantId(),
                isSales ? up.getId() : null, isSales, pageable));
    }

    @GetMapping("/me")
    @PreAuthorize("hasRole('SALES')")
    public ResponseEntity<List<PayrollRecordResponse>> getMyPayrolls(@AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.getMyPayrolls(up.getId()));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT','SALES')")
    public ResponseEntity<PayrollRecordResponse> getPayroll(@PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.getPayroll(id, up.getTenantId(), up.getId(), isSales(up)));
    }

    @GetMapping("/{id}/details")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT','SALES')")
    public ResponseEntity<PayrollDetailsResponse> getPayrollDetails(@PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.getPayrollDetails(id, up.getTenantId(), up.getId(), isSales(up)));
    }

    @PostMapping("/{id}/confirm")
    @PreAuthorize("hasRole('ACCOUNTANT')")
    public ResponseEntity<PayrollRecordResponse> confirmPayroll(@PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.confirmPayroll(id, currentUser(up)));
    }

    @GetMapping("/{id}/transfer")
    @PreAuthorize("hasRole('ACCOUNTANT')")
    public ResponseEntity<PayrollTransferResponse> getPayrollTransfer(@PathVariable Long id,
            @RequestParam(required = false) String payingBankApp,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.getPayrollTransfer(id, up.getTenantId(), payingBankApp));
    }

    @PostMapping("/{id}/transfer/mark-transferred")
    @PreAuthorize("hasRole('ACCOUNTANT')")
    public ResponseEntity<PayrollTransferResponse> markPayrollTransferred(@PathVariable Long id,
            @Valid @RequestBody MarkPayrollTransferredRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(payrollService.markTransferred(id, request, currentUser(up)));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ACCOUNTANT')")
    public ResponseEntity<Void> deleteDraftPayroll(@PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal up) {
        payrollService.deleteDraftPayroll(id, currentUser(up));
        return ResponseEntity.noContent().build();
    }

    private User currentUser(UserPrincipal up) {
        return userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }

    private boolean isSales(UserPrincipal up) {
        return up.getAuthorities().stream().anyMatch(a -> a.getAuthority().equals("ROLE_SALES"));
    }
}
