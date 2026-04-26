package com.invenaudit.repository;

import com.invenaudit.entity.StockTransaction;
import com.invenaudit.entity.TransactionStatus;
import com.invenaudit.entity.TransactionType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface StockTransactionRepository extends JpaRepository<StockTransaction, Long> {
    Page<StockTransaction> findByTenantIdAndTransactionType(
            Long tenantId, TransactionType type, Pageable pageable);
    Page<StockTransaction> findByTenantIdAndWarehouseId(
            Long tenantId, Long warehouseId, Pageable pageable);
    Optional<StockTransaction> findByExternalId(UUID externalId);
    List<StockTransaction> findByTenantIdAndTransactionDateBetween(
            Long tenantId, LocalDate from, LocalDate to);
    List<StockTransaction> findByTenantIdAndTransactionTypeAndTransactionDateBetween(
            Long tenantId, TransactionType type, LocalDate from, LocalDate to);
}
