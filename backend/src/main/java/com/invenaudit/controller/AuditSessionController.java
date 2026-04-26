package com.invenaudit.controller;

import com.invenaudit.dto.request.AuditLineRequest;
import com.invenaudit.dto.request.AuditSessionRequest;
import com.invenaudit.dto.response.AuditSessionResponse;
import com.invenaudit.entity.User;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import com.invenaudit.service.AuditSessionService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/audit-sessions")
@RequiredArgsConstructor
@Tag(name = "Audit Sessions", description = "Stock take / audit management")
public class AuditSessionController {

    private final AuditSessionService auditSessionService;
    private final UserRepository userRepository;

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    @Operation(summary = "Create a new audit session for a warehouse")
    public ResponseEntity<AuditSessionResponse> createSession(
            @Valid @RequestBody AuditSessionRequest request,
            @AuthenticationPrincipal UserPrincipal principal) {
        User user = getUser(principal);
        return ResponseEntity.ok(auditSessionService.createSession(request, user));
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT', 'AUDITOR')")
    @Operation(summary = "List audit sessions")
    public ResponseEntity<Page<AuditSessionResponse>> getSessions(
            @AuthenticationPrincipal UserPrincipal principal, Pageable pageable) {
        return ResponseEntity.ok(auditSessionService.getSessions(principal.getTenantId(), pageable));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT', 'AUDITOR', 'WAREHOUSE')")
    @Operation(summary = "Get audit session details with lines")
    public ResponseEntity<AuditSessionResponse> getSession(@PathVariable UUID id) {
        return ResponseEntity.ok(auditSessionService.getSession(id));
    }

    @PostMapping("/{id}/count")
    @PreAuthorize("hasAnyRole('ADMIN', 'WAREHOUSE', 'ACCOUNTANT')")
    @Operation(summary = "Record actual count for a product in audit session")
    public ResponseEntity<AuditSessionResponse> recordCount(
            @PathVariable UUID id,
            @Valid @RequestBody AuditLineRequest request,
            @AuthenticationPrincipal UserPrincipal principal) {
        User user = getUser(principal);
        return ResponseEntity.ok(auditSessionService.recordCount(id, request, user));
    }

    @PostMapping("/{id}/submit-review")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT', 'WAREHOUSE')")
    @Operation(summary = "Submit audit session for review")
    public ResponseEntity<AuditSessionResponse> submitForReview(
            @PathVariable UUID id,
            @AuthenticationPrincipal UserPrincipal principal) {
        User user = getUser(principal);
        return ResponseEntity.ok(auditSessionService.submitForReview(id, user));
    }

    @PostMapping("/{id}/approve")
    @PreAuthorize("hasAnyRole('ADMIN', 'ACCOUNTANT')")
    @Operation(summary = "Approve audit session and adjust inventory for discrepancies")
    public ResponseEntity<AuditSessionResponse> approveSession(
            @PathVariable UUID id,
            @AuthenticationPrincipal UserPrincipal principal) {
        User user = getUser(principal);
        return ResponseEntity.ok(auditSessionService.approveSession(id, user));
    }

    private User getUser(UserPrincipal principal) {
        return userRepository.findById(principal.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }
}
