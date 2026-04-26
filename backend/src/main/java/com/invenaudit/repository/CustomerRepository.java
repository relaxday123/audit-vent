package com.invenaudit.repository;

import com.invenaudit.entity.Customer;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CustomerRepository extends JpaRepository<Customer, Long> {
 Optional<Customer> findByExternalId(UUID externalId);
 List<Customer> findByTenantIdAndIsDeletedFalse(Long tenantId);
 boolean existsByTenantIdAndPhone(Long tenantId, String phone);
 Optional<Customer> findByTenantIdAndIdAndIsDeletedFalse(Long tenantId, Long id);
}
