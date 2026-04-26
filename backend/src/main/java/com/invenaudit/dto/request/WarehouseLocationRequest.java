package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class WarehouseLocationRequest {
    @NotBlank(message = "Code is required")
    private String code;
    private String description;
}
