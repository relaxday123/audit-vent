package com.invenaudit.controller;

import com.invenaudit.dto.request.StockTransactionRequest;
import com.invenaudit.dto.response.InventoryResponse;
import com.invenaudit.dto.response.StockTransactionResponse;
import com.invenaudit.entity.TransactionType;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.StockTransactionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/stock-transactions")
@RequiredArgsConstructor
@Tag(name = "Stock Transactions", description = "Stock In/Out transactions and approval")
public class StockTransactionController {

    private final StockTransactionService transactionService;
    private final UserRepository userRepository;

    @PostMapping("/in")
    @PreAuthorize("hasAnyRole('ADMIN', 'WAREHOUSE')")
    public ResponseEntity<StockTransactionResponse> createStockIn(
            @Valid @RequestBody StockTransactionRequest request,
            @AuthenticationPrincipal UserPrincipal principal) {
        User user = getUser(principal);
        return ResponseEntity.ok(transactionService.createStockIn(request, user));
    }

    @PostMapping("/out")
    @PreAuthorize("hasAnyRole('ADMIN', 'WAREHOUSE')")
    public ResponseEntity<StockTransactionResponse> createStockOut(
            @Valid @RequestBody StockTransactionRequest request,
            @AuthenticationPrincipal UserPrincipal principal) {
        User user = getUser(principal);
        return ResponseEntity.ok(transactionService.createStockOut(request, user));
    }

    @PostMapping("/transfer")
    @PreAuthorize("hasAnyRole('ADMIN', 'WAREHOUSE')")
    @Operation(summary = "Create a warehouse transfer transaction")
    public ResponseEntity<StockTransactionResponse> createTransfer(
            @Valid @RequestBody StockTransactionRequest request,
            @AuthenticationPrincipal UserPrincipal principal) {
        User user = getUser(principal);
        return ResponseEntity.ok(transactionService.createTransfer(request, user));
    }

    @PostMapping("/{id}/approve")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    public ResponseEntity<StockTransactionResponse> approve(
            @PathVariable UUID id,
            @AuthenticationPrincipal UserPrincipal principal) {
        User user = getUser(principal);
        return ResponseEntity.ok(transactionService.approveTransaction(id, user));
    }

    @GetMapping("/{id}")
    public ResponseEntity<StockTransactionResponse> getTransaction(@PathVariable UUID id) {
        return ResponseEntity.ok(transactionService.getTransaction(id));
    }

    @GetMapping("/in")
    public ResponseEntity<Page<StockTransactionResponse>> getStockInTransactions(
            @AuthenticationPrincipal UserPrincipal principal, Pageable pageable) {
        return ResponseEntity.ok(transactionService.getTransactions(
                principal.getTenantId(), TransactionType.STOCK_IN, pageable));
    }

    @GetMapping("/out")
    public ResponseEntity<Page<StockTransactionResponse>> getStockOutTransactions(
            @AuthenticationPrincipal UserPrincipal principal, Pageable pageable) {
        return ResponseEntity.ok(transactionService.getTransactions(
                principal.getTenantId(), TransactionType.STOCK_OUT, pageable));
    }

    @GetMapping("/transfer")
    public ResponseEntity<Page<StockTransactionResponse>> getTransferTransactions(
            @AuthenticationPrincipal UserPrincipal principal, Pageable pageable) {
        return ResponseEntity.ok(transactionService.getTransactions(
                principal.getTenantId(), TransactionType.TRANSFER, pageable));
    }

    private User getUser(UserPrincipal principal) {
        return userRepository.findById(principal.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }
}
