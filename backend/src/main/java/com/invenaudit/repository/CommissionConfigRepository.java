package com.invenaudit.repository;

import com.invenaudit.entity.CommissionConfig;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface CommissionConfigRepository extends JpaRepository<CommissionConfig, Long> {
 Optional<CommissionConfig> findByUserId(Long userId);
}
