package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class RefreshTokenRequest {
    @NotBlank(message = "Phiên đăng nhập là thông tin bắt buộc.")
    private String refreshToken;
}
