package com.invenaudit.dto.request;

import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class MarkPayrollTransferredRequest {
    @Size(max = 100)
    private String reference;

    @Size(max = 500)
    private String note;
}
