package com.invenaudit.controller;

import com.invenaudit.dto.request.WarehouseLocationRequest;
import com.invenaudit.dto.request.WarehouseRequest;
import com.invenaudit.dto.response.WarehouseLocationResponse;
import com.invenaudit.dto.response.WarehouseResponse;
import com.invenaudit.entity.Tenant;
import com.invenaudit.entity.Warehouse;
import com.invenaudit.entity.WarehouseLocation;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.TenantRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.WarehouseService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/v1/warehouses")
@RequiredArgsConstructor
@Tag(name = "Warehouses", description = "Warehouse and location management")
public class WarehouseController {

    private final WarehouseService warehouseService;
    private final TenantRepository tenantRepository;

    @GetMapping
    @Operation(summary = "List all warehouses for the tenant")
    public ResponseEntity<List<WarehouseResponse>> getAll(@AuthenticationPrincipal UserPrincipal principal) {
        return ResponseEntity.ok(
                warehouseService.getWarehouses(principal.getTenantId())
                        .stream().map(WarehouseResponse::from).collect(Collectors.toList()));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get warehouse by ID")
    public ResponseEntity<WarehouseResponse> getById(@PathVariable UUID id) {
        return ResponseEntity.ok(WarehouseResponse.from(warehouseService.getByExternalId(id)));
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Create a new warehouse")
    public ResponseEntity<WarehouseResponse> create(@Valid @RequestBody WarehouseRequest request,
                                                     @AuthenticationPrincipal UserPrincipal principal) {
        Tenant tenant = tenantRepository.findById(principal.getTenantId())
                .orElseThrow(() -> new ResourceNotFoundException("Tenant not found"));
        Warehouse warehouse = warehouseService.create(
                request.getName(), request.getCode(), request.getAddress(),
                request.getManagerId(), tenant);
        return ResponseEntity.ok(WarehouseResponse.from(warehouse));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Update a warehouse")
    public ResponseEntity<WarehouseResponse> update(@PathVariable UUID id,
                                                     @Valid @RequestBody WarehouseRequest request) {
        Warehouse warehouse = warehouseService.update(id, request.getName(),
                request.getCode(), request.getAddress(), request.getManagerId());
        return ResponseEntity.ok(WarehouseResponse.from(warehouse));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Soft-delete a warehouse")
    public ResponseEntity<Void> delete(@PathVariable UUID id) {
        warehouseService.delete(id);
        return ResponseEntity.noContent().build();
    }

    // ========== Locations ==========

    @GetMapping("/{id}/locations")
    @Operation(summary = "List locations in a warehouse")
    public ResponseEntity<List<WarehouseLocationResponse>> getLocations(@PathVariable UUID id) {
        Warehouse warehouse = warehouseService.getByExternalId(id);
        return ResponseEntity.ok(
                warehouseService.getLocations(warehouse.getId())
                        .stream().map(WarehouseLocationResponse::from).collect(Collectors.toList()));
    }

    @PostMapping("/{id}/locations")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Add a location to a warehouse")
    public ResponseEntity<WarehouseLocationResponse> createLocation(
            @PathVariable UUID id,
            @Valid @RequestBody WarehouseLocationRequest request) {
        Warehouse warehouse = warehouseService.getByExternalId(id);
        WarehouseLocation location = warehouseService.createLocation(
                warehouse.getId(), request.getCode(), request.getDescription());
        return ResponseEntity.ok(WarehouseLocationResponse.from(location));
    }

    @DeleteMapping("/{id}/locations/{locationId}")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Delete a warehouse location")
    public ResponseEntity<Void> deleteLocation(@PathVariable UUID id,
                                                @PathVariable Long locationId) {
        warehouseService.deleteLocation(locationId);
        return ResponseEntity.noContent().build();
    }
}
