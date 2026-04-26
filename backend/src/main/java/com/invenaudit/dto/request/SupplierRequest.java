package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class SupplierRequest {
    @NotBlank(message = "Name is required")
    private String name;
    private String code;
    private String taxCode;
    private String phone;
    private String email;
    private String address;
    private String contactName;
}
