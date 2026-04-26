package com.invenaudit.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.time.LocalDate;
import java.util.List;

@Data
public class StockTransactionRequest {
    @NotNull(message = "Kho là thông tin bắt buộc.")
    private Long warehouseId;
    private Long toWarehouseId;
    private Long supplierId;
    private String referenceNo;
    private String note;
    private LocalDate transactionDate;
    @NotEmpty(message = "Vui lòng chọn ít nhất một mặt hàng.")
    @Valid
    private List<TransactionLineRequest> lines;
}
