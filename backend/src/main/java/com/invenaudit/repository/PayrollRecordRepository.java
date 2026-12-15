package com.invenaudit.repository;

import com.invenaudit.entity.PayrollRecord;
import com.invenaudit.entity.PayrollStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface PayrollRecordRepository extends JpaRepository<PayrollRecord, Long> {
    Page<PayrollRecord> findByTenantIdOrderByPeriodEndDesc(Long tenantId, Pageable pageable);
    Page<PayrollRecord> findByUserIdOrderByPeriodEndDesc(Long userId, Pageable pageable);
    List<PayrollRecord> findByUserIdOrderByPeriodEndDesc(Long userId);
    Optional<PayrollRecord> findByIdAndTenantId(Long id, Long tenantId);
    boolean existsByTenantIdAndUserIdAndPeriodStartAndPeriodEndAndStatus(Long tenantId, Long userId, LocalDate periodStart, LocalDate periodEnd, PayrollStatus status);

    @Modifying
    @Query("DELETE FROM PayrollRecord p WHERE p.tenant.id = :tenantId AND p.periodStart = :periodStart AND p.periodEnd = :periodEnd AND p.status = 'DRAFT'")
    void deleteDraftsByPeriod(@Param("tenantId") Long tenantId, @Param("periodStart") LocalDate periodStart, @Param("periodEnd") LocalDate periodEnd);
}
