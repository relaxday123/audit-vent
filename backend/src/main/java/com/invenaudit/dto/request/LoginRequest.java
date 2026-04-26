package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class LoginRequest {
    @NotBlank(message = "Email là thông tin bắt buộc.")
    private String email;
    @NotBlank(message = "Mật khẩu là thông tin bắt buộc.")
    private String password;
}
