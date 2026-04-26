package com.invenaudit.repository;

import com.invenaudit.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
import java.util.UUID;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    Optional<User> findByExternalId(UUID externalId);
    boolean existsByEmail(String email);
    java.util.List<User> findByTenantIdAndIsDeletedFalse(Long tenantId);
}
