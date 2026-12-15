package com.invenaudit.dto.response;

import com.invenaudit.entity.PayrollRecord;
import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
public class PayrollTransferResponse {
    private Long payrollId;
    private Long userId;
    private String userName;
    private LocalDate periodStart;
    private LocalDate periodEnd;
    private BigDecimal amount;
    private String bankCode;
    private String bankBin;
    private String bankName;
    private String accountNumber;
    private String accountName;
    private String transferContent;
    private String vietQrImageUrl;
    private String vietQrDeeplinkUrl;
    private String transferStatus;
    private LocalDateTime transferredAt;
    private String transferredByName;
    private String transferReference;
    private String transferNote;

    public static PayrollTransferResponse from(PayrollRecord payroll,
                                               String vietQrImageUrl,
                                               String vietQrDeeplinkUrl) {
        return PayrollTransferResponse.builder()
                .payrollId(payroll.getId())
                .userId(payroll.getUser().getId())
                .userName(payroll.getUser().getFullName())
                .periodStart(payroll.getPeriodStart())
                .periodEnd(payroll.getPeriodEnd())
                .amount(payroll.getTotalSalary())
                .bankCode(payroll.getTransferBankCode())
                .bankBin(payroll.getTransferBankBin())
                .bankName(payroll.getTransferBankName())
                .accountNumber(payroll.getTransferAccountNumber())
                .accountName(payroll.getTransferAccountName())
                .transferContent(payroll.getTransferContent())
                .vietQrImageUrl(vietQrImageUrl)
                .vietQrDeeplinkUrl(vietQrDeeplinkUrl)
                .transferStatus(payroll.getTransferStatus().name())
                .transferredAt(payroll.getTransferredAt())
                .transferredByName(payroll.getTransferredBy() != null ? payroll.getTransferredBy().getFullName() : null)
                .transferReference(payroll.getTransferReference())
                .transferNote(payroll.getTransferNote())
                .build();
    }
}
