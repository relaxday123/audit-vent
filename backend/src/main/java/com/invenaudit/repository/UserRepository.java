package com.invenaudit.repository;

import com.invenaudit.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    Optional<User> findByExternalId(UUID externalId);
    boolean existsByEmail(String email);
    List<User> findByTenantIdAndIsDeletedFalse(Long tenantId);

    @Query("SELECT DISTINCT u FROM User u JOIN u.roles r WHERE u.tenant.id = :tenantId AND u.isDeleted = false AND r.name = :roleName")
    List<User> findActiveByTenantIdAndRoleName(@Param("tenantId") Long tenantId, @Param("roleName") String roleName);
}
