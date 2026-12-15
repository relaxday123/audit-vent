package com.invenaudit.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import lombok.Data;
import java.util.Set;

@Data
public class CreateUserRequest {
    @NotBlank @Email
    private String email;
    @NotBlank
    private String password;
    @NotBlank
    private String fullName;
    private String phone;
    private String bankCode;
    private String bankBin;
    private String bankName;
    private String bankAccountNumber;
    private String bankAccountName;
    @NotEmpty
    private Set<String> roles;
}
