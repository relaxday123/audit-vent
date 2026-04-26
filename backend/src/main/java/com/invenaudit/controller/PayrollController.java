package com.invenaudit.controller;

import com.invenaudit.dto.request.PayrollCalculateRequest;
import com.invenaudit.dto.response.PayrollRecordResponse;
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

import java.math.BigDecimal;

@RestController
@RequestMapping("/api/v1/payroll")
@RequiredArgsConstructor
public class PayrollController {

    private final PayrollService payrollService;
    private final UserRepository userRepository;

    @GetMapping
    public ResponseEntity<Page<PayrollRecordResponse>> getPayrolls(@AuthenticationPrincipal UserPrincipal up,
            @PageableDefault(size = 20, sort = "periodEnd", direction = Sort.Direction.DESC) Pageable pageable) {
        boolean isSales = up.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES"));
        return ResponseEntity.ok(payrollService.getPayrolls(up.getTenantId(),
                isSales ? up.getId() : null, isSales, pageable));
    }

    @PostMapping("/salary-config")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> setSalaryConfig(@RequestParam Long userId, @RequestParam BigDecimal baseSalary,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        payrollService.setSalaryConfig(userId, baseSalary, user);
        return ResponseEntity.ok().build();
    }

    @PostMapping("/commission-config")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT')")
    public ResponseEntity<Void> setCommissionConfig(@RequestParam Long userId, @RequestParam BigDecimal rate,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        payrollService.setCommissionConfig(userId, rate, user);
        return ResponseEntity.ok().build();
    }

    @PostMapping("/calculate")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT')")
    public ResponseEntity<PayrollRecordResponse> calculatePayroll(@Valid @RequestBody PayrollCalculateRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        return ResponseEntity.ok(payrollService.calculatePayroll(request, user));
    }

    @PostMapping("/{id}/confirm")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT')")
    public ResponseEntity<PayrollRecordResponse> confirmPayroll(@PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        return ResponseEntity.ok(payrollService.confirmPayroll(id, user));
    }
}
