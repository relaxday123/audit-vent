package com.invenaudit.service;

import com.invenaudit.entity.Warehouse;
import com.invenaudit.entity.WarehouseLocation;
import com.invenaudit.entity.Tenant;
import com.invenaudit.entity.User;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.repository.WarehouseLocationRepository;
import com.invenaudit.repository.WarehouseRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class WarehouseService {

    private final WarehouseRepository warehouseRepository;
    private final WarehouseLocationRepository locationRepository;
    private final UserRepository userRepository;

    // ========== Warehouses ==========

    @Transactional(readOnly = true)
    public List<Warehouse> getWarehouses(Long tenantId) {
        return warehouseRepository.findByTenantIdAndIsDeletedFalse(tenantId);
    }

    @Transactional(readOnly = true)
    public Warehouse getByExternalId(UUID externalId) {
        return warehouseRepository.findByExternalId(externalId)
                .orElseThrow(() -> new ResourceNotFoundException("Warehouse not found"));
    }

    @Transactional
    public Warehouse create(String name, String code, String address, Long managerId, Tenant tenant) {
        if (warehouseRepository.existsByTenantIdAndCode(tenant.getId(), code)) {
            throw new BadRequestException("Warehouse code '" + code + "' already exists");
        }

        User manager = null;
        if (managerId != null) {
            manager = userRepository.findById(managerId).orElse(null);
        }

        Warehouse warehouse = Warehouse.builder()
                .tenant(tenant)
                .name(name)
                .code(code)
                .address(address)
                .manager(manager)
                .build();

        return warehouseRepository.save(warehouse);
    }

    @Transactional
    public Warehouse update(UUID externalId, String name, String code, String address, Long managerId) {
        Warehouse warehouse = getByExternalId(externalId);

        if (!warehouse.getCode().equals(code)
                && warehouseRepository.existsByTenantIdAndCode(warehouse.getTenant().getId(), code)) {
            throw new BadRequestException("Warehouse code '" + code + "' already exists");
        }

        User manager = null;
        if (managerId != null) {
            manager = userRepository.findById(managerId).orElse(null);
        }

        warehouse.setName(name);
        warehouse.setCode(code);
        warehouse.setAddress(address);
        warehouse.setManager(manager);
        return warehouseRepository.save(warehouse);
    }

    @Transactional
    public void delete(UUID externalId) {
        Warehouse warehouse = getByExternalId(externalId);
        warehouse.setIsDeleted(true);
        warehouseRepository.save(warehouse);
    }

    // ========== Warehouse Locations ==========

    @Transactional(readOnly = true)
    public List<WarehouseLocation> getLocations(Long warehouseId) {
        return locationRepository.findByWarehouseId(warehouseId);
    }

    @Transactional
    public WarehouseLocation createLocation(Long warehouseId, String code, String description) {
        Warehouse warehouse = warehouseRepository.findById(warehouseId)
                .orElseThrow(() -> new ResourceNotFoundException("Warehouse not found"));

        WarehouseLocation location = WarehouseLocation.builder()
                .warehouse(warehouse)
                .code(code)
                .description(description)
                .build();

        return locationRepository.save(location);
    }

    @Transactional
    public void deleteLocation(Long locationId) {
        locationRepository.deleteById(locationId);
    }
}
