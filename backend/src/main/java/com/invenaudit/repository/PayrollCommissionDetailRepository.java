package com.invenaudit.repository;

import com.invenaudit.entity.PayrollCommissionDetail;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.util.List;

public interface PayrollCommissionDetailRepository extends JpaRepository<PayrollCommissionDetail, Long> {
    List<PayrollCommissionDetail> findByPayrollIdOrderByPaidAt(Long payrollId);

    @Modifying
    @Query("DELETE FROM PayrollCommissionDetail d WHERE d.payroll.id = :payrollId")
    void deleteByPayrollId(@Param("payrollId") Long payrollId);

    @Modifying
    @Query("DELETE FROM PayrollCommissionDetail d WHERE d.payroll.tenant.id = :tenantId AND d.payroll.periodStart = :periodStart AND d.payroll.periodEnd = :periodEnd AND d.payroll.status = 'DRAFT'")
    void deleteDraftDetailsByPeriod(@Param("tenantId") Long tenantId, @Param("periodStart") LocalDate periodStart, @Param("periodEnd") LocalDate periodEnd);
}
