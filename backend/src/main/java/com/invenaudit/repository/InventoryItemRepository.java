package com.invenaudit.repository;

import com.invenaudit.entity.InventoryItem;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface InventoryItemRepository extends JpaRepository<InventoryItem, Long> {
    List<InventoryItem> findByTenantIdAndWarehouseId(Long tenantId, Long warehouseId);
    List<InventoryItem> findByTenantIdAndProductId(Long tenantId, Long productId);
    List<InventoryItem> findByTenantId(Long tenantId);
    Optional<InventoryItem> findByProductIdAndWarehouseIdAndLocationId(
            Long productId, Long warehouseId, Long locationId);
}
