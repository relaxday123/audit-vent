package com.invenaudit.dto.request;

import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.time.LocalDate;
import java.util.List;

@Data
public class PayrollCalculateRequest {
    @NotNull(message = "Ngày bắt đầu là thông tin bắt buộc.")
    private LocalDate periodStart;

    @NotNull(message = "Ngày kết thúc là thông tin bắt buộc.")
    private LocalDate periodEnd;

    private List<Long> userIds;
}
