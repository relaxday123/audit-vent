package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;
import java.time.LocalDate;

@Data
public class AuditSessionRequest {
    @NotBlank(message = "Kho là thông tin bắt buộc.")
    private String warehouseId;

    @NotBlank(message = "Tên phiên kiểm kê là thông tin bắt buộc.")
    private String name;

    private LocalDate startDate;
    private String notes;
}
