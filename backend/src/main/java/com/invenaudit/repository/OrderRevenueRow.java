package com.invenaudit.repository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

public interface OrderRevenueRow {
    Long getOrderId();
    LocalDateTime getOrderDateTime();
    LocalDateTime getPaidAt();
    BigDecimal getGrossAmount();
    BigDecimal getReturnAmount();
    BigDecimal getNetAmount();
}
