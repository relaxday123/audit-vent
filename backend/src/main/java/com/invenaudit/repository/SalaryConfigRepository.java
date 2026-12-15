package com.invenaudit.repository;

import com.invenaudit.entity.SalaryConfig;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface SalaryConfigRepository extends JpaRepository<SalaryConfig, Long> {
    Optional<SalaryConfig> findByUserId(Long userId);
    Optional<SalaryConfig> findTopByUserIdAndEffectiveDateLessThanEqualOrderByEffectiveDateDesc(Long userId, LocalDate effectiveDate);
    Optional<SalaryConfig> findByUserIdAndEffectiveDate(Long userId, LocalDate effectiveDate);
    List<SalaryConfig> findByTenantId(Long tenantId);
}
