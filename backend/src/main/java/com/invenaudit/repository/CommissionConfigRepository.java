package com.invenaudit.repository;

import com.invenaudit.entity.CommissionConfig;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface CommissionConfigRepository extends JpaRepository<CommissionConfig, Long> {
    Optional<CommissionConfig> findByUserId(Long userId);
    Optional<CommissionConfig> findTopByUserIdAndEffectiveDateLessThanEqualOrderByEffectiveDateDesc(Long userId, LocalDate effectiveDate);
    Optional<CommissionConfig> findByUserIdAndEffectiveDate(Long userId, LocalDate effectiveDate);
    List<CommissionConfig> findByTenantId(Long tenantId);
}
