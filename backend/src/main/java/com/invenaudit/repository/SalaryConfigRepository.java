package com.invenaudit.repository;

import com.invenaudit.entity.SalaryConfig;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface SalaryConfigRepository extends JpaRepository<SalaryConfig, Long> {
 Optional<SalaryConfig> findByUserId(Long userId);
}
