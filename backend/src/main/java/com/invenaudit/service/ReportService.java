package com.invenaudit.service;

import com.invenaudit.dto.response.InventoryReportItem;
import com.invenaudit.dto.response.InventoryReportResponse;
import com.invenaudit.dto.response.TransactionReportResponse;
import com.invenaudit.entity.InventoryItem;
import com.invenaudit.entity.StockTransaction;
import com.invenaudit.entity.TransactionType;
import com.invenaudit.repository.InventoryItemRepository;
import com.invenaudit.repository.StockTransactionRepository;
import lombok.RequiredArgsConstructor;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReportService {

    private final InventoryItemRepository inventoryItemRepository;
    private final StockTransactionRepository transactionRepository;

    @Transactional(readOnly = true)
    public InventoryReportResponse getInventoryReport(Long tenantId, Long warehouseId) {
        List<InventoryItem> items;
        if (warehouseId != null) {
            items = inventoryItemRepository.findByTenantIdAndWarehouseId(tenantId, warehouseId);
        } else {
            items = inventoryItemRepository.findByTenantId(tenantId);
        }

        List<InventoryReportItem> reportItems = items.stream().map(item -> {
            BigDecimal costPrice = item.getProduct().getCostPrice() != null
                    ? item.getProduct().getCostPrice() : BigDecimal.ZERO;
            BigDecimal totalValue = costPrice.multiply(item.getQuantity());
            BigDecimal minStock = item.getProduct().getMinStockQty() != null
                    ? item.getProduct().getMinStockQty() : BigDecimal.ZERO;

            return InventoryReportItem.builder()
                    .productName(item.getProduct().getName())
                    .productBarcode(item.getProduct().getBarcode())
                    .productSku(item.getProduct().getSku())
                    .categoryName(item.getProduct().getCategory() != null
                            ? item.getProduct().getCategory().getName() : null)
                    .warehouseName(item.getWarehouse().getName())
                    .locationCode(item.getLocation() != null ? item.getLocation().getCode() : null)
                    .quantity(item.getQuantity())
                    .unit(item.getUnit())
                    .costPrice(costPrice)
                    .totalValue(totalValue)
                    .minStockQty(minStock)
                    .belowMinimum(item.getQuantity().compareTo(minStock) < 0)
                    .build();
        }).collect(Collectors.toList());

        BigDecimal totalValue = reportItems.stream()
                .map(InventoryReportItem::getTotalValue)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        long lowStockCount = reportItems.stream().filter(InventoryReportItem::isBelowMinimum).count();

        return InventoryReportResponse.builder()
                .totalProducts(reportItems.size())
                .totalValue(totalValue)
                .lowStockCount((int) lowStockCount)
                .items(reportItems)
                .build();
    }

    @Transactional(readOnly = true)
    public List<InventoryReportItem> getLowStockReport(Long tenantId) {
        List<InventoryItem> items = inventoryItemRepository.findByTenantId(tenantId);
        return items.stream()
                .filter(item -> {
                    BigDecimal minStock = item.getProduct().getMinStockQty() != null
                            ? item.getProduct().getMinStockQty() : BigDecimal.ZERO;
                    return minStock.compareTo(BigDecimal.ZERO) > 0
                            && item.getQuantity().compareTo(minStock) < 0;
                })
                .map(item -> InventoryReportItem.builder()
                        .productName(item.getProduct().getName())
                        .productBarcode(item.getProduct().getBarcode())
                        .productSku(item.getProduct().getSku())
                        .warehouseName(item.getWarehouse().getName())
                        .quantity(item.getQuantity())
                        .unit(item.getUnit())
                        .minStockQty(item.getProduct().getMinStockQty())
                        .belowMinimum(true)
                        .build())
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public TransactionReportResponse getTransactionReport(Long tenantId,
                                                           LocalDate fromDate, LocalDate toDate) {
        List<StockTransaction> transactions = transactionRepository
                .findByTenantIdAndTransactionDateBetween(tenantId, fromDate, toDate);

        List<TransactionReportResponse.TransactionReportItem> items = transactions.stream()
                .map(txn -> {
                    BigDecimal totalValue = txn.getLines().stream()
                            .map(l -> l.getTotalCost() != null ? l.getTotalCost() : BigDecimal.ZERO)
                            .reduce(BigDecimal.ZERO, BigDecimal::add);

                    return TransactionReportResponse.TransactionReportItem.builder()
                            .referenceNo(txn.getReferenceNo())
                            .transactionType(txn.getTransactionType().name())
                            .status(txn.getStatus().name())
                            .warehouseName(txn.getWarehouse().getName())
                            .supplierName(txn.getSupplier() != null ? txn.getSupplier().getName() : null)
                            .transactionDate(txn.getTransactionDate())
                            .createdByName(txn.getCreatedBy().getFullName())
                            .lineCount(txn.getLines().size())
                            .totalValue(totalValue)
                            .build();
                })
                .collect(Collectors.toList());

        BigDecimal stockInValue = items.stream()
                .filter(i -> "STOCK_IN".equals(i.getTransactionType()))
                .map(TransactionReportResponse.TransactionReportItem::getTotalValue)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        BigDecimal stockOutValue = items.stream()
                .filter(i -> "STOCK_OUT".equals(i.getTransactionType()))
                .map(TransactionReportResponse.TransactionReportItem::getTotalValue)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        int stockInCount = (int) items.stream()
                .filter(i -> "STOCK_IN".equals(i.getTransactionType())).count();
        int stockOutCount = (int) items.stream()
                .filter(i -> "STOCK_OUT".equals(i.getTransactionType())).count();

        return TransactionReportResponse.builder()
                .fromDate(fromDate)
                .toDate(toDate)
                .totalStockIn(stockInCount)
                .totalStockOut(stockOutCount)
                .totalStockInValue(stockInValue)
                .totalStockOutValue(stockOutValue)
                .items(items)
                .build();
    }

    public byte[] exportInventoryReportExcel(Long tenantId, Long warehouseId) throws IOException {
        InventoryReportResponse report = getInventoryReport(tenantId, warehouseId);

        try (XSSFWorkbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Inventory Report");

            // Header style
            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);

            // Header row
            Row header = sheet.createRow(0);
            String[] columns = {"Product", "Barcode", "SKU", "Category", "Warehouse",
                    "Location", "Quantity", "Unit", "Cost Price", "Total Value", "Min Stock", "Low Stock?"};
            for (int i = 0; i < columns.length; i++) {
                Cell cell = header.createCell(i);
                cell.setCellValue(columns[i]);
                cell.setCellStyle(headerStyle);
            }

            // Data rows
            int rowNum = 1;
            for (InventoryReportItem item : report.getItems()) {
                Row row = sheet.createRow(rowNum++);
                row.createCell(0).setCellValue(item.getProductName());
                row.createCell(1).setCellValue(item.getProductBarcode() != null ? item.getProductBarcode() : "");
                row.createCell(2).setCellValue(item.getProductSku() != null ? item.getProductSku() : "");
                row.createCell(3).setCellValue(item.getCategoryName() != null ? item.getCategoryName() : "");
                row.createCell(4).setCellValue(item.getWarehouseName());
                row.createCell(5).setCellValue(item.getLocationCode() != null ? item.getLocationCode() : "");
                row.createCell(6).setCellValue(item.getQuantity().doubleValue());
                row.createCell(7).setCellValue(item.getUnit());
                row.createCell(8).setCellValue(item.getCostPrice().doubleValue());
                row.createCell(9).setCellValue(item.getTotalValue().doubleValue());
                row.createCell(10).setCellValue(item.getMinStockQty() != null ? item.getMinStockQty().doubleValue() : 0);
                row.createCell(11).setCellValue(item.isBelowMinimum() ? "YES" : "");
            }

            // Auto-size columns
            for (int i = 0; i < columns.length; i++) {
                sheet.autoSizeColumn(i);
            }

            ByteArrayOutputStream out = new ByteArrayOutputStream();
            workbook.write(out);
            return out.toByteArray();
        }
    }
}
