package com.invenaudit.controller;

import com.invenaudit.dto.request.CategoryRequest;
import com.invenaudit.dto.response.CategoryResponse;
import com.invenaudit.entity.Category;
import com.invenaudit.entity.Tenant;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.TenantRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.CategoryService;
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
@RequestMapping("/api/v1/categories")
@RequiredArgsConstructor
@Tag(name = "Categories", description = "Hierarchical product category management")
public class CategoryController {

    private final CategoryService categoryService;
    private final TenantRepository tenantRepository;

    @GetMapping
    @Operation(summary = "List all categories for the tenant")
    public ResponseEntity<List<CategoryResponse>> getAll(@AuthenticationPrincipal UserPrincipal principal) {
        return ResponseEntity.ok(
                categoryService.getAllCategories(principal.getTenantId())
                        .stream().map(CategoryResponse::from).collect(Collectors.toList()));
    }

    @GetMapping("/tree")
    @Operation(summary = "List root categories (tree top level)")
    public ResponseEntity<List<CategoryResponse>> getRoots(@AuthenticationPrincipal UserPrincipal principal) {
        return ResponseEntity.ok(
                categoryService.getRootCategories(principal.getTenantId())
                        .stream().map(CategoryResponse::from).collect(Collectors.toList()));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    @Operation(summary = "Create a new category")
    public ResponseEntity<CategoryResponse> create(@Valid @RequestBody CategoryRequest request,
                                                    @AuthenticationPrincipal UserPrincipal principal) {
        Tenant tenant = tenantRepository.findById(principal.getTenantId())
                .orElseThrow(() -> new ResourceNotFoundException("Tenant not found"));
        Category category = categoryService.create(request.getName(), request.getCode(),
                request.getParentId(), tenant);
        return ResponseEntity.ok(CategoryResponse.from(category));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    @Operation(summary = "Update a category")
    public ResponseEntity<CategoryResponse> update(@PathVariable Long id,
                                                    @Valid @RequestBody CategoryRequest request) {
        Category category = categoryService.update(id, request.getName(),
                request.getCode(), request.getParentId());
        return ResponseEntity.ok(CategoryResponse.from(category));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Soft-delete a category")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        categoryService.delete(id);
        return ResponseEntity.noContent().build();
    }
}
