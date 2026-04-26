package com.invenaudit.dto.response;

import com.invenaudit.entity.AuditLine;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data @Builder
public class AuditLineResponse {
    private Long id;
    private String productName;
    private String productBarcode;
    private String productSku;
    private BigDecimal systemQty;
    private BigDecimal actualQty;
    private BigDecimal difference;
    private String note;
    private String countedByName;
    private LocalDateTime countedAt;

    public static AuditLineResponse from(AuditLine l) {
        return AuditLineResponse.builder()
                .id(l.getId())
                .productName(l.getProduct().getName())
                .productBarcode(l.getProduct().getBarcode())
                .productSku(l.getProduct().getSku())
                .systemQty(l.getSystemQty())
                .actualQty(l.getActualQty())
                .difference(l.getDifference())
                .note(l.getNote())
                .countedByName(l.getCountedBy() != null ? l.getCountedBy().getFullName() : null)
                .countedAt(l.getCountedAt())
                .build();
    }
}
