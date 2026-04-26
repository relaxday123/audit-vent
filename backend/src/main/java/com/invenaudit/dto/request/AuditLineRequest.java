package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import lombok.Data;
import java.math.BigDecimal;

@Data
public class AuditLineRequest {
    @NotNull
    private Long productId;

    @NotNull
    @PositiveOrZero
    private BigDecimal actualQty;

    private String note;
}
