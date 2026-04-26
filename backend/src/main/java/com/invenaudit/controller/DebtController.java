package com.invenaudit.controller;

import com.invenaudit.dto.request.DebtPaymentRequest;
import com.invenaudit.dto.response.CustomerDebtResponse;
import com.invenaudit.dto.response.DebtPaymentResponse;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.DebtService;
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
@RequestMapping("/api/v1/debt")
@RequiredArgsConstructor
public class DebtController {

    private final DebtService debtService;
    private final UserRepository userRepository;

    @GetMapping
    public ResponseEntity<List<CustomerDebtResponse>> getAllDebts(@AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(debtService.getAllDebts(up.getTenantId()));
    }

    @GetMapping("/{customerId}/payments")
    public ResponseEntity<Page<DebtPaymentResponse>> getPaymentHistory(@PathVariable Long customerId,
            @PageableDefault(size = 20, sort = "paidAt", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(debtService.getPaymentHistory(customerId, pageable));
    }

    @PostMapping("/payment")
    @PreAuthorize("hasAnyRole('ADMIN','SALES','ACCOUNTANT')")
    public ResponseEntity<DebtPaymentResponse> recordPayment(@Valid @RequestBody DebtPaymentRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        return ResponseEntity.ok(debtService.recordPayment(request, user));
    }
}
