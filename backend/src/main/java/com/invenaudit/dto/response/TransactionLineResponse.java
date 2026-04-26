package com.invenaudit.dto.response;

import com.invenaudit.entity.TransactionLine;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;

@Data @Builder
public class TransactionLineResponse {
    private Long id;
    private String productName;
    private String productBarcode;
    private BigDecimal quantity;
    private String unit;
    private BigDecimal unitCost;
    private BigDecimal totalCost;
    private String locationCode;
    private String note;

    public static TransactionLineResponse from(TransactionLine l) {
        return TransactionLineResponse.builder()
                .id(l.getId())
                .productName(l.getProduct().getName())
                .productBarcode(l.getProduct().getBarcode())
                .quantity(l.getQuantity())
                .unit(l.getUnit())
                .unitCost(l.getUnitCost())
                .totalCost(l.getTotalCost())
                .locationCode(l.getLocation() != null ? l.getLocation().getCode() : null)
                .note(l.getNote())
                .build();
    }
}
