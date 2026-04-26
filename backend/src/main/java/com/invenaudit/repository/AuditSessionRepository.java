package com.invenaudit.repository;

import com.invenaudit.entity.AuditSession;
import com.invenaudit.entity.AuditStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
import java.util.UUID;

public interface AuditSessionRepository extends JpaRepository<AuditSession, Long> {
    Page<AuditSession> findByTenantId(Long tenantId, Pageable pageable);
    Page<AuditSession> findByTenantIdAndStatus(Long tenantId, AuditStatus status, Pageable pageable);
    Page<AuditSession> findByTenantIdAndWarehouseId(Long tenantId, Long warehouseId, Pageable pageable);
    Optional<AuditSession> findByExternalId(UUID externalId);
}
