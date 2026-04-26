package com.invenaudit.dto.response;

import com.invenaudit.entity.StockTransaction;
import lombok.Builder;
import lombok.Data;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Data @Builder
public class StockTransactionResponse {
    private UUID id;
    private String transactionType;
    private String status;
    private String referenceNo;
    private String warehouseName;
    private String toWarehouseName;
    private String supplierName;
    private String note;
    private LocalDate transactionDate;
    private String createdByName;
    private String approvedByName;
    private LocalDateTime approvedAt;
    private LocalDateTime createdAt;
    private List<TransactionLineResponse> lines;

    public static StockTransactionResponse from(StockTransaction t) {
        return StockTransactionResponse.builder()
                .id(t.getExternalId())
                .transactionType(t.getTransactionType().name())
                .status(t.getStatus().name())
                .referenceNo(t.getReferenceNo())
                .warehouseName(t.getWarehouse().getName())
                .toWarehouseName(t.getToWarehouse() != null ? t.getToWarehouse().getName() : null)
                .supplierName(t.getSupplier() != null ? t.getSupplier().getName() : null)
                .note(t.getNote())
                .transactionDate(t.getTransactionDate())
                .createdByName(t.getCreatedBy().getFullName())
                .approvedByName(t.getApprovedBy() != null ? t.getApprovedBy().getFullName() : null)
                .approvedAt(t.getApprovedAt())
                .createdAt(t.getCreatedAt())
                .lines(t.getLines().stream().map(TransactionLineResponse::from).collect(Collectors.toList()))
                .build();
    }
}
