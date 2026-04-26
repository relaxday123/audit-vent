package com.invenaudit.controller;

import com.invenaudit.dto.request.CashTransactionRequest;
import com.invenaudit.dto.response.CashTransactionResponse;
import com.invenaudit.dto.response.CashbookResponse;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.AccountingService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;

@RestController
@RequestMapping("/api/v1/accounting")
@RequiredArgsConstructor
public class AccountingController {

    private final AccountingService accountingService;
    private final UserRepository userRepository;

    @PostMapping("/receipts")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT')")
    public ResponseEntity<CashTransactionResponse> createReceipt(@Valid @RequestBody CashTransactionRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        request.setTransactionType("RECEIPT");
        return ResponseEntity.ok(accountingService.createTransaction(request, user));
    }

    @PostMapping("/payments")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT')")
    public ResponseEntity<CashTransactionResponse> createPayment(@Valid @RequestBody CashTransactionRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        User user = userRepository.findById(up.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        request.setTransactionType("PAYMENT");
        return ResponseEntity.ok(accountingService.createTransaction(request, user));
    }

    @GetMapping("/cashbook")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT')")
    public ResponseEntity<Page<CashTransactionResponse>> getCashbook(@AuthenticationPrincipal UserPrincipal up,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate,
            @PageableDefault(size = 50, sort = "transactionDate", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(accountingService.getCashbook(up.getTenantId(), startDate, endDate, pageable));
    }

    @GetMapping("/cashbook/summary")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT')")
    public ResponseEntity<CashbookResponse> getCashbookSummary(@AuthenticationPrincipal UserPrincipal up,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        return ResponseEntity.ok(accountingService.getCashbookSummary(up.getTenantId(), startDate, endDate));
    }
}
