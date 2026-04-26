package com.invenaudit.repository;

import com.invenaudit.entity.PayrollRecord;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PayrollRecordRepository extends JpaRepository<PayrollRecord, Long> {
 Page<PayrollRecord> findByTenantIdOrderByPeriodEndDesc(Long tenantId, Pageable pageable);
 Page<PayrollRecord> findByUserIdOrderByPeriodEndDesc(Long userId, Pageable pageable);
}
