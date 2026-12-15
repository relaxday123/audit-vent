package com.invenaudit.controller;

import com.invenaudit.dto.request.CreateUserRequest;
import com.invenaudit.dto.request.UserBankAccountRequest;
import com.invenaudit.dto.response.UserResponse;
import com.invenaudit.entity.Tenant;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.TenantRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/users")
@RequiredArgsConstructor
@Tag(name = "Users", description = "User management (Admin only)")
public class UserController {

    private final UserService userService;
    private final TenantRepository tenantRepository;

    @GetMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<UserResponse>> getAllUsers(@AuthenticationPrincipal UserPrincipal principal) {
        return ResponseEntity.ok(userService.getAllUsers(principal.getTenantId()));
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<UserResponse> createUser(@Valid @RequestBody CreateUserRequest request,
                                                    @AuthenticationPrincipal UserPrincipal principal) {
        Tenant tenant = tenantRepository.findById(principal.getTenantId())
                .orElseThrow(() -> new ResourceNotFoundException("Tenant not found"));
        return ResponseEntity.ok(userService.createUser(request, tenant));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<UserResponse> updateUser(@PathVariable UUID id,
                                                    @Valid @RequestBody CreateUserRequest request) {
        return ResponseEntity.ok(userService.updateUser(id, request));
    }

    @PatchMapping("/{id}/bank-account")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<UserResponse> updateBankAccount(@PathVariable UUID id,
                                                          @Valid @RequestBody UserBankAccountRequest request) {
        return ResponseEntity.ok(userService.updateBankAccount(id, request));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> deactivateUser(@PathVariable UUID id) {
        userService.deactivateUser(id);
        return ResponseEntity.noContent().build();
    }
}
