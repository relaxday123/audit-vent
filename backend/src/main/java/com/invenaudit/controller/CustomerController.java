package com.invenaudit.controller;

import com.invenaudit.dto.request.CustomerRequest;
import com.invenaudit.dto.response.CustomerResponse;
import com.invenaudit.entity.Tenant;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.TenantRepository;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.CustomerService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customers")
@RequiredArgsConstructor
public class CustomerController {

    private final CustomerService customerService;
    private final TenantRepository tenantRepository;
    private final UserRepository userRepository;

    @GetMapping
    public ResponseEntity<List<CustomerResponse>> getCustomers(@AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(customerService.getCustomers(up.getTenantId()));
    }

    @GetMapping("/{id}")
    public ResponseEntity<CustomerResponse> getCustomer(@PathVariable UUID id,
            @AuthenticationPrincipal UserPrincipal up) {
        return ResponseEntity.ok(customerService.getCustomer(id, up.getTenantId()));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT','SALES')")
    public ResponseEntity<CustomerResponse> createCustomer(@Valid @RequestBody CustomerRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        Tenant tenant = tenantRepository.findById(up.getTenantId())
                .orElseThrow(() -> new ResourceNotFoundException("Tenant not found"));
        return ResponseEntity.ok(customerService.createCustomer(request, tenant));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','ACCOUNTANT','SALES')")
    public ResponseEntity<CustomerResponse> updateCustomer(@PathVariable UUID id,
            @Valid @RequestBody CustomerRequest request,
            @AuthenticationPrincipal UserPrincipal up) {
        Tenant tenant = tenantRepository.findById(up.getTenantId())
                .orElseThrow(() -> new ResourceNotFoundException("Tenant not found"));
        return ResponseEntity.ok(customerService.updateCustomer(id, request, tenant));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> deleteCustomer(@PathVariable UUID id,
            @AuthenticationPrincipal UserPrincipal up) {
        Tenant tenant = tenantRepository.findById(up.getTenantId())
                .orElseThrow(() -> new ResourceNotFoundException("Tenant not found"));
        customerService.deactivateCustomer(id, tenant);
        return ResponseEntity.noContent().build();
    }
}
