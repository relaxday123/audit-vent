package com.invenaudit.repository;

import com.invenaudit.entity.Product;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
import java.util.UUID;

public interface ProductRepository extends JpaRepository<Product, Long> {
    Page<Product> findByTenantIdAndIsDeletedFalse(Long tenantId, Pageable pageable);
    Optional<Product> findByTenantIdAndBarcodeAndIsDeletedFalse(Long tenantId, String barcode);
    Optional<Product> findByExternalId(UUID externalId);
    Optional<Product> findByTenantIdAndSkuAndIsDeletedFalse(Long tenantId, String sku);
}
