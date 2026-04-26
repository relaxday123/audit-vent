package com.invenaudit.controller;

import com.invenaudit.dto.request.SupplierRequest;
import com.invenaudit.dto.response.SupplierResponse;
import com.invenaudit.entity.Supplier;
import com.invenaudit.entity.Tenant;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.TenantRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.SupplierService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/v1/suppliers")
@RequiredArgsConstructor
@Tag(name = "Suppliers", description = "Supplier management")
public class SupplierController {

    private final SupplierService supplierService;
    private final TenantRepository tenantRepository;

    @GetMapping
    @Operation(summary = "List all suppliers for the tenant")
    public ResponseEntity<List<SupplierResponse>> getAll(@AuthenticationPrincipal UserPrincipal principal) {
        return ResponseEntity.ok(
                supplierService.getSuppliers(principal.getTenantId())
                        .stream().map(SupplierResponse::from).collect(Collectors.toList()));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get a supplier by ID")
    public ResponseEntity<SupplierResponse> getById(@PathVariable Long id) {
        return ResponseEntity.ok(SupplierResponse.from(supplierService.getById(id)));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    @Operation(summary = "Create a new supplier")
    public ResponseEntity<SupplierResponse> create(@Valid @RequestBody SupplierRequest request,
                                                    @AuthenticationPrincipal UserPrincipal principal) {
        Tenant tenant = tenantRepository.findById(principal.getTenantId())
                .orElseThrow(() -> new ResourceNotFoundException("Tenant not found"));

        Supplier supplier = Supplier.builder()
                .tenant(tenant)
                .name(request.getName())
                .code(request.getCode())
                .taxCode(request.getTaxCode())
                .phone(request.getPhone())
                .email(request.getEmail())
                .address(request.getAddress())
                .contactName(request.getContactName())
                .build();

        return ResponseEntity.ok(SupplierResponse.from(supplierService.create(supplier)));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    @Operation(summary = "Update a supplier")
    public ResponseEntity<SupplierResponse> update(@PathVariable Long id,
                                                    @Valid @RequestBody SupplierRequest request) {
        Supplier updated = Supplier.builder()
                .name(request.getName())
                .code(request.getCode())
                .taxCode(request.getTaxCode())
                .phone(request.getPhone())
                .email(request.getEmail())
                .address(request.getAddress())
                .contactName(request.getContactName())
                .build();

        return ResponseEntity.ok(SupplierResponse.from(supplierService.update(id, updated)));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Soft-delete a supplier")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        supplierService.delete(id);
        return ResponseEntity.noContent().build();
    }
}
