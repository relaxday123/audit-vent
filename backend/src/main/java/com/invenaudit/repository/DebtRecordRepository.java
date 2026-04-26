package com.invenaudit.repository;

import com.invenaudit.entity.DebtRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface DebtRecordRepository extends JpaRepository<DebtRecord, Long> {
 Optional<DebtRecord> findByCustomerId(Long customerId);
 Optional<DebtRecord> findByTenantIdAndCustomerId(Long tenantId, Long customerId);
}
