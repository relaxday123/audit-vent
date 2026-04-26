package com.invenaudit.controller;

import com.invenaudit.dto.response.InventoryReportItem;
import com.invenaudit.dto.response.InventoryReportResponse;
import com.invenaudit.dto.response.TransactionReportResponse;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.ReportService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/v1/reports")
@RequiredArgsConstructor
@Tag(name = "Reports", description = "Inventory and transaction reports with export")
public class ReportController {

    private final ReportService reportService;

    @GetMapping("/inventory")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT', 'AUDITOR')")
    @Operation(summary = "Get inventory report with stock values")
    public ResponseEntity<InventoryReportResponse> getInventoryReport(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestParam(required = false) Long warehouseId) {
        return ResponseEntity.ok(reportService.getInventoryReport(principal.getTenantId(), warehouseId));
    }

    @GetMapping("/low-stock")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT', 'AUDITOR')")
    @Operation(summary = "Get products below minimum stock level")
    public ResponseEntity<List<InventoryReportItem>> getLowStockReport(
            @AuthenticationPrincipal UserPrincipal principal) {
        return ResponseEntity.ok(reportService.getLowStockReport(principal.getTenantId()));
    }

    @GetMapping("/transactions")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT', 'AUDITOR')")
    @Operation(summary = "Get transaction report by date range")
    public ResponseEntity<TransactionReportResponse> getTransactionReport(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate fromDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate toDate) {
        return ResponseEntity.ok(
                reportService.getTransactionReport(principal.getTenantId(), fromDate, toDate));
    }

    @GetMapping("/inventory/export")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT', 'AUDITOR')")
    @Operation(summary = "Export inventory report as Excel file")
    public ResponseEntity<byte[]> exportInventoryReport(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestParam(required = false) Long warehouseId) throws IOException {
        byte[] excelData = reportService.exportInventoryReportExcel(principal.getTenantId(), warehouseId);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        "attachment; filename=inventory_report_" + LocalDate.now() + ".xlsx")
                .contentType(MediaType.parseMediaType(
                        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                .body(excelData);
    }
}
