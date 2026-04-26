package com.invenaudit.repository;

import com.invenaudit.entity.CashTransaction;
import com.invenaudit.entity.CashTxnType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public interface CashTransactionRepository extends JpaRepository<CashTransaction, Long> {
 Page<CashTransaction> findByTenantIdAndTransactionDateBetweenOrderByTransactionDateDesc(
 Long tenantId, LocalDate start, LocalDate end, Pageable pageable);
 @Query("SELECT COALESCE(SUM(c.amount), 0) FROM CashTransaction c " +
 "WHERE c.tenant.id = :tenantId " +
 "AND c.transactionType = :type " +
 "AND c.transactionDate BETWEEN :start AND :end")
 BigDecimal sumAmountByTenantAndTypeAndDateRange(
 @Param("tenantId") Long tenantId,
 @Param("type") CashTxnType type,
 @Param("start") LocalDate start,
 @Param("end") LocalDate end);
}
