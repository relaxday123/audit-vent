package com.invenaudit.repository;

import com.invenaudit.entity.Tenant;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
import java.util.UUID;

public interface TenantRepository extends JpaRepository<Tenant, Long> {
    Optional<Tenant> findByExternalId(UUID externalId);
}
