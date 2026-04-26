package com.invenaudit.controller;

import com.invenaudit.dto.response.InventoryResponse;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.StockTransactionService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/inventory")
@RequiredArgsConstructor
@Tag(name = "Inventory", description = "Real-time inventory stock levels")
public class InventoryController {

    private final StockTransactionService transactionService;

    /// INV-05: Xem tồn kho (View Inventory) — SRS v2.0
    /// Permission: All (Admin, Sales, Accountant)
    @GetMapping("/stock")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT', 'SALES')")
    @Operation(summary = "Get current stock levels", description = "Returns inventory quantities, optionally filtered by warehouse")
    public ResponseEntity<List<InventoryResponse>> getStock(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestParam(required = false) Long warehouseId) {
        return ResponseEntity.ok(transactionService.getStock(principal.getTenantId(), warehouseId));
    }
}
