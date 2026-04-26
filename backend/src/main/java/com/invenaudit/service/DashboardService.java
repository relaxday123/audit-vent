package com.invenaudit.service;

import com.invenaudit.dto.response.DashboardResponse;
import com.invenaudit.entity.CashTxnType;
import com.invenaudit.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class DashboardService {

    private final OrderRepository orderRepository;
    private final DebtRecordRepository debtRecordRepository;
    private final InventoryItemRepository inventoryItemRepository;
    private final ProductRepository productRepository;
    private final CashTransactionRepository cashTxRepository;

    @Transactional(readOnly = true)
    public DashboardResponse getSummary(Long tenantId) {
        LocalDate today = LocalDate.now();
        LocalDateTime startOfDay = today.atStartOfDay();
        LocalDateTime endOfDay = today.atTime(23, 59, 59);

        BigDecimal todayRevenue = orderRepository.sumTodayRevenue(tenantId, startOfDay, endOfDay);
        long todaySalesCount = orderRepository.findByTenantId(tenantId,
                PageRequest.of(0, 1)).getTotalElements();

        BigDecimal totalDebt = debtRecordRepository.findAll().stream()
                .filter(dr -> dr.getTenant().getId().equals(tenantId))
                .map(dr -> dr.getTotalDebt())
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        long lowStockCount = productRepository.findByTenantIdAndIsDeletedFalse(tenantId,
                org.springframework.data.domain.Pageable.unpaged()).getContent().stream()
                .filter(p -> p.getMinStockQty() != null && p.getMinStockQty().compareTo(BigDecimal.ZERO) > 0)
                .filter(p -> {
                    BigDecimal qty = inventoryItemRepository.findByTenantId(tenantId).stream()
                            .filter(i -> i.getProduct().getId().equals(p.getId()))
                            .map(i -> i.getQuantity())
                            .reduce(BigDecimal.ZERO, BigDecimal::add);
                    return qty.compareTo(p.getMinStockQty()) < 0;
                })
                .count();

        BigDecimal todayReceipts = cashTxRepository.sumAmountByTenantAndTypeAndDateRange(
                tenantId, CashTxnType.RECEIPT, today, today);
        BigDecimal todayPayments = cashTxRepository.sumAmountByTenantAndTypeAndDateRange(
                tenantId, CashTxnType.PAYMENT, today, today);

        BigDecimal receipts = todayReceipts != null ? todayReceipts : BigDecimal.ZERO;
        BigDecimal payments = todayPayments != null ? todayPayments : BigDecimal.ZERO;

        return DashboardResponse.builder()
                .todayRevenue(todayRevenue != null ? todayRevenue : BigDecimal.ZERO)
                .todaySalesCount(todaySalesCount)
                .totalOutstandingDebt(totalDebt)
                .lowStockCount(lowStockCount)
                .todayReceipts(receipts)
                .todayPayments(payments)
                .netCashFlow(receipts.subtract(payments))
                .build();
    }
}
