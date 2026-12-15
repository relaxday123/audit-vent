package com.invenaudit.service;

import com.invenaudit.dto.request.AuditLineRequest;
import com.invenaudit.dto.request.AuditSessionRequest;
import com.invenaudit.dto.response.AuditSessionResponse;
import com.invenaudit.entity.*;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AuditSessionService {

    private final AuditSessionRepository sessionRepository;
    private final AuditLineRepository lineRepository;
    private final WarehouseRepository warehouseRepository;
    private final ProductRepository productRepository;
    private final InventoryItemRepository inventoryItemRepository;
    private final StockTransactionRepository transactionRepository;
    private final AuditLogRepository auditLogRepository;

    @Transactional
    public AuditSessionResponse createSession(AuditSessionRequest request, User currentUser) {
        Warehouse warehouse = resolveWarehouse(request.getWarehouseId());

        AuditSession session = AuditSession.builder()
                .tenant(currentUser.getTenant())
                .warehouse(warehouse)
                .name(request.getName())
                .startDate(request.getStartDate() != null ? request.getStartDate() : LocalDate.now())
                .notes(request.getNotes())
                .createdBy(currentUser)
                .build();

        // Auto-populate lines from current inventory for this warehouse
        List<InventoryItem> inventoryItems = inventoryItemRepository
                .findByTenantIdAndWarehouseId(currentUser.getTenant().getId(), warehouse.getId());

        for (InventoryItem inv : inventoryItems) {
            AuditLine line = AuditLine.builder()
                    .auditSession(session)
                    .product(inv.getProduct())
                    .systemQty(inv.getQuantity())
                    .build();
            session.getLines().add(line);
        }

        AuditSession saved = sessionRepository.save(session);

        logAction(currentUser.getTenant().getId(), currentUser.getId(),
                "CREATE_AUDIT_SESSION", "audit_sessions", saved.getId(), null, "OPEN");

        return AuditSessionResponse.from(saved);
    }

    @Transactional(readOnly = true)
    public Page<AuditSessionResponse> getSessions(Long tenantId, Pageable pageable) {
        return sessionRepository.findByTenantId(tenantId, pageable)
                .map(AuditSessionResponse::summary);
    }

    @Transactional(readOnly = true)
    public AuditSessionResponse getSession(UUID externalId) {
        AuditSession session = sessionRepository.findByExternalId(externalId)
                .orElseThrow(() -> new ResourceNotFoundException("Audit session not found"));
        return AuditSessionResponse.from(session);
    }

    @Transactional
    public AuditSessionResponse recordCount(UUID sessionExternalId, AuditLineRequest request, User currentUser) {
        AuditSession session = sessionRepository.findByExternalId(sessionExternalId)
                .orElseThrow(() -> new ResourceNotFoundException("Audit session not found"));

        if (session.getStatus() != AuditStatus.OPEN) {
            throw new BadRequestException("Audit session is not open for counting");
        }

        // Find the existing line for this product, or create one
        AuditLine line = session.getLines().stream()
                .filter(l -> l.getProduct().getId().equals(request.getProductId()))
                .findFirst()
                .orElse(null);

        if (line == null) {
            // Product not in initial inventory — add it as a new finding
            Product product = productRepository.findById(request.getProductId())
                    .orElseThrow(() -> new BadRequestException("Product not found"));
            line = AuditLine.builder()
                    .auditSession(session)
                    .product(product)
                    .systemQty(BigDecimal.ZERO)
                    .build();
            session.getLines().add(line);
        }

        line.setActualQty(request.getActualQty());
        line.setNote(request.getNote());
        line.setCountedBy(currentUser);
        line.setCountedAt(LocalDateTime.now());

        sessionRepository.save(session);

        logAction(session.getTenant().getId(), currentUser.getId(),
                "RECORD_AUDIT_COUNT", "audit_lines", line.getId(),
                null, "actualQty=" + request.getActualQty());

        return AuditSessionResponse.from(session);
    }

    @Transactional
    public AuditSessionResponse submitForReview(UUID sessionExternalId, User currentUser) {
        AuditSession session = sessionRepository.findByExternalId(sessionExternalId)
                .orElseThrow(() -> new ResourceNotFoundException("Audit session not found"));

        if (session.getStatus() != AuditStatus.OPEN) {
            throw new BadRequestException("Only OPEN sessions can be submitted for review");
        }

        session.setStatus(AuditStatus.IN_REVIEW);
        sessionRepository.save(session);

        logAction(session.getTenant().getId(), currentUser.getId(),
                "SUBMIT_AUDIT_REVIEW", "audit_sessions", session.getId(), "OPEN", "IN_REVIEW");

        return AuditSessionResponse.from(session);
    }

    @Transactional
    public AuditSessionResponse approveSession(UUID sessionExternalId, User approver) {
        AuditSession session = sessionRepository.findByExternalId(sessionExternalId)
                .orElseThrow(() -> new ResourceNotFoundException("Audit session not found"));

        if (session.getStatus() != AuditStatus.IN_REVIEW) {
            throw new BadRequestException("Only IN_REVIEW sessions can be approved");
        }

        session.setStatus(AuditStatus.APPROVED);
        session.setApprovedBy(approver);
        session.setEndDate(LocalDate.now());
        sessionRepository.save(session);

        // Create ADJUSTMENT transactions for discrepancies
        createAdjustmentTransactions(session, approver);

        logAction(session.getTenant().getId(), approver.getId(),
                "APPROVE_AUDIT_SESSION", "audit_sessions", session.getId(), "IN_REVIEW", "APPROVED");

        return AuditSessionResponse.from(session);
    }

    private void createAdjustmentTransactions(AuditSession session, User approver) {
        List<AuditLine> discrepancies = session.getLines().stream()
                .filter(l -> l.getActualQty() != null && l.getDifference() != null
                        && l.getDifference().compareTo(BigDecimal.ZERO) != 0)
                .toList();

        if (discrepancies.isEmpty()) return;

        StockTransaction adjustment = StockTransaction.builder()
                .tenant(session.getTenant())
                .warehouse(session.getWarehouse())
                .transactionType(TransactionType.ADJUSTMENT)
                .status(TransactionStatus.APPROVED)
                .referenceNo("ADJ-AUDIT-" + session.getExternalId().toString().substring(0, 8))
                .note("Auto-adjustment from audit session: " + session.getName())
                .createdBy(approver)
                .approvedBy(approver)
                .approvedAt(LocalDateTime.now())
                .build();

        for (AuditLine line : discrepancies) {
            TransactionLine txnLine = TransactionLine.builder()
                    .transaction(adjustment)
                    .product(line.getProduct())
                    .quantity(line.getDifference().abs())
                    .unit(line.getProduct().getBaseUnit())
                    .note("Audit adjustment: system=" + line.getSystemQty() + ", actual=" + line.getActualQty())
                    .build();
            adjustment.getLines().add(txnLine);

            // Update inventory to match actual quantity
            InventoryItem invItem = inventoryItemRepository
                    .findByProductIdAndWarehouseIdAndLocationId(
                            line.getProduct().getId(), session.getWarehouse().getId(), null)
                    .orElse(null);

            if (invItem != null) {
                invItem.setQuantity(line.getActualQty());
                inventoryItemRepository.save(invItem);
            } else if (line.getActualQty().compareTo(BigDecimal.ZERO) > 0) {
                InventoryItem newItem = InventoryItem.builder()
                        .tenant(session.getTenant())
                        .product(line.getProduct())
                        .warehouse(session.getWarehouse())
                        .quantity(line.getActualQty())
                        .unit(line.getProduct().getBaseUnit())
                        .build();
                inventoryItemRepository.save(newItem);
            }
        }

        transactionRepository.save(adjustment);
    }

    private Warehouse resolveWarehouse(String warehouseId) {
        try {
            UUID externalId = UUID.fromString(warehouseId);
            return warehouseRepository.findByExternalId(externalId)
                    .orElseThrow(() -> new BadRequestException("Warehouse not found"));
        } catch (IllegalArgumentException ignored) {
            try {
                Long internalId = Long.valueOf(warehouseId);
                return warehouseRepository.findById(internalId)
                        .orElseThrow(() -> new BadRequestException("Warehouse not found"));
            } catch (NumberFormatException ex) {
                throw new BadRequestException("Invalid warehouse ID");
            }
        }
    }

    private void logAction(Long tenantId, Long userId, String action,
                           String entityType, Long entityId, String oldVal, String newVal) {
        AuditLog log = AuditLog.builder()
                .tenantId(tenantId)
                .userId(userId)
                .action(action)
                .entityType(entityType)
                .entityId(entityId != null ? entityId : 0L)
                .oldValue(oldVal)
                .newValue(newVal)
                .build();
        auditLogRepository.save(log);
    }
}
