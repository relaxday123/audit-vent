package com.invenaudit.repository;

import com.invenaudit.entity.WarehouseLocation;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface WarehouseLocationRepository extends JpaRepository<WarehouseLocation, Long> {
    List<WarehouseLocation> findByWarehouseId(Long warehouseId);
}
