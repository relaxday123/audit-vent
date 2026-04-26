package com.invenaudit.repository;

import com.invenaudit.entity.AuditLine;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface AuditLineRepository extends JpaRepository<AuditLine, Long> {
    List<AuditLine> findByAuditSessionId(Long auditSessionId);
}
