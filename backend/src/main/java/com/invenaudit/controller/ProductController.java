package com.invenaudit.controller;

import com.invenaudit.dto.request.ProductRequest;
import com.invenaudit.dto.response.ProductResponse;
import com.invenaudit.entity.Tenant;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.TenantRepository;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.ProductService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/products")
@RequiredArgsConstructor
@Tag(name = "Products", description = "Product catalog management")
public class ProductController {

    private final ProductService productService;
    private final TenantRepository tenantRepository;
    private final UserRepository userRepository;

    @GetMapping
    public ResponseEntity<Page<ProductResponse>> getProducts(@AuthenticationPrincipal UserPrincipal principal,
                                                              Pageable pageable) {
        return ResponseEntity.ok(productService.getProducts(principal.getTenantId(), pageable));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ProductResponse> getProductById(@AuthenticationPrincipal UserPrincipal principal,
                                                           @PathVariable UUID id) {
        return ResponseEntity.ok(productService.getProductById(principal.getTenantId(), id));
    }

    @GetMapping("/barcode/{code}")
    public ResponseEntity<ProductResponse> getByBarcode(@AuthenticationPrincipal UserPrincipal principal,
                                                         @PathVariable String code) {
        return ResponseEntity.ok(productService.getByBarcode(principal.getTenantId(), code));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    public ResponseEntity<ProductResponse> createProduct(@Valid @RequestBody ProductRequest request,
                                                          @AuthenticationPrincipal UserPrincipal principal) {
        Tenant tenant = tenantRepository.findById(principal.getTenantId())
                .orElseThrow(() -> new ResourceNotFoundException("Tenant not found"));
        User user = userRepository.findById(principal.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        return ResponseEntity.ok(productService.createProduct(request, tenant, user));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    public ResponseEntity<ProductResponse> updateProduct(@PathVariable UUID id,
                                                          @Valid @RequestBody ProductRequest request) {
        return ResponseEntity.ok(productService.updateProduct(id, request));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    public ResponseEntity<Void> deleteProduct(@PathVariable UUID id) {
        productService.deleteProduct(id);
        return ResponseEntity.noContent().build();
    }
}
