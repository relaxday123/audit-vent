package com.invenaudit.dto.request;

import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class UserBankAccountRequest {
    @Size(max = 20)
    private String bankCode;

    @Size(max = 20)
    private String bankBin;

    @Size(max = 120)
    private String bankName;

    @Size(min = 6, max = 19)
    private String bankAccountNumber;

    @Size(min = 5, max = 50)
    private String bankAccountName;
}
