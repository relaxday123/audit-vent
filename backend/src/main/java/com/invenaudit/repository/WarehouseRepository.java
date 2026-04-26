package com.invenaudit.repository;

import com.invenaudit.entity.Warehouse;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface WarehouseRepository extends JpaRepository<Warehouse, Long> {
    List<Warehouse> findByTenantIdAndIsDeletedFalse(Long tenantId);
    Optional<Warehouse> findByExternalId(UUID externalId);
    boolean existsByTenantIdAndCode(Long tenantId, String code);
}
