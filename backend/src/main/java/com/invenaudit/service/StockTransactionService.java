package com.invenaudit.service;

import com.invenaudit.dto.request.StockTransactionRequest;
import com.invenaudit.dto.request.TransactionLineRequest;
import com.invenaudit.dto.response.InventoryResponse;
import com.invenaudit.dto.response.StockTransactionResponse;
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
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class StockTransactionService {

 private final StockTransactionRepository transactionRepository;
 private final ProductRepository productRepository;
 private final WarehouseRepository warehouseRepository;
 private final SupplierRepository supplierRepository;
 private final InventoryItemRepository inventoryItemRepository;
 private final WarehouseLocationRepository locationRepository;
 private final AuditLogRepository auditLogRepository;

  @Transactional
 public StockTransactionResponse createStockIn(StockTransactionRequest request, User currentUser) {
 return createTransaction(request, TransactionType.STOCK_IN, currentUser);
 }

 @Transactional
 public StockTransactionResponse createStockOut(StockTransactionRequest request, User currentUser) {
 return createTransaction(request, TransactionType.STOCK_OUT, currentUser);
 }

 @Transactional
 public StockTransactionResponse createTransfer(StockTransactionRequest request, User currentUser) {
 if (request.getToWarehouseId() == null) {
 throw new BadRequestException("Destination warehouse is required for transfers");
 }
 if (request.getWarehouseId().equals(request.getToWarehouseId())) {
 throw new BadRequestException("Source and destination warehouse cannot be the same");
 }
 return createTransaction(request, TransactionType.TRANSFER, currentUser);
 }

 @Transactional
 public StockTransactionResponse approveTransaction(UUID externalId, User approver) {
 StockTransaction txn = transactionRepository.findByExternalId(externalId)
 .orElseThrow(() -> new ResourceNotFoundException("Transaction not found"));

 if (txn.getStatus() != TransactionStatus.PENDING) {
 throw new BadRequestException("Transaction must be PENDING to approve");
 }

 txn.setStatus(TransactionStatus.APPROVED);
 txn.setApprovedBy(approver);
 txn.setApprovedAt(LocalDateTime.now());
 transactionRepository.save(txn);

 // Update inventory
 for (TransactionLine line : txn.getLines()) {
 updateInventory(txn, line);
 }

 logAction(txn.getTenant().getId(), approver.getId(),
 "APPROVE_" + txn.getTransactionType().name(),
 "stock_transactions", txn.getId(), null, txn.getStatus().name());

 return StockTransactionResponse.from(txn);
 }

 @Transactional(readOnly = true)
 public Page<StockTransactionResponse> getTransactions(Long tenantId, TransactionType type, Pageable pageable) {
 return transactionRepository.findByTenantIdAndTransactionType(tenantId, type, pageable)
 .map(StockTransactionResponse::from);
 }

 @Transactional(readOnly = true)
 public StockTransactionResponse getTransaction(UUID externalId) {
 StockTransaction txn = transactionRepository.findByExternalId(externalId)
 .orElseThrow(() -> new ResourceNotFoundException("Transaction not found"));
 return StockTransactionResponse.from(txn);
 }

 @Transactional(readOnly = true)
 public List<InventoryResponse> getStock(Long tenantId, Long warehouseId) {
 List<InventoryItem> items;
 if (warehouseId != null) {
 items = inventoryItemRepository.findByTenantIdAndWarehouseId(tenantId, warehouseId);
 } else {
 // P0-BE-01 FIX: call findByTenantId (all warehouses) instead of wrong findByTenantIdAndProductId
 items = inventoryItemRepository.findByTenantId(tenantId);
 }
 return items.stream().map(InventoryResponse::from).collect(Collectors.toList());
 }

 private StockTransactionResponse createTransaction(StockTransactionRequest request,
 TransactionType type, User currentUser) {
 Warehouse warehouse = warehouseRepository.findById(request.getWarehouseId())
 .orElseThrow(() -> new BadRequestException("Warehouse not found"));

 Warehouse toWarehouse = null;
 if (request.getToWarehouseId() != null) {
 toWarehouse = warehouseRepository.findById(request.getToWarehouseId())
 .orElseThrow(() -> new BadRequestException("Destination warehouse not found"));
 }

 Supplier supplier = null;
 if (request.getSupplierId() != null) {
 supplier = supplierRepository.findById(request.getSupplierId())
 .orElseThrow(() -> new BadRequestException("Supplier not found"));
 }

 if (type == TransactionType.ADJUSTMENT && (request.getNote() == null || request.getNote().isBlank())) {
 throw new BadRequestException("Reason/note is required for inventory adjustment");
 }

 // For STOCK_OUT and TRANSFER, validate stock availability before persisting anything.
 if (type == TransactionType.STOCK_OUT || type == TransactionType.TRANSFER) {
 for (TransactionLineRequest lineReq : request.getLines()) {
 validateStockAvailability(lineReq.getProductId(), warehouse.getId(),
 lineReq.getLocationId(), lineReq.getQuantity());
 }
 }

 boolean autoApply = type == TransactionType.STOCK_IN || type == TransactionType.STOCK_OUT;
 TransactionStatus initialStatus = autoApply ? TransactionStatus.APPROVED : TransactionStatus.DRAFT;

 StockTransaction txn = StockTransaction.builder()
 .tenant(currentUser.getTenant())
 .warehouse(warehouse)
 .toWarehouse(toWarehouse)
 .transactionType(type)
 .status(initialStatus)
 .referenceNo(request.getReferenceNo())
 .supplier(supplier)
 .note(request.getNote())
 .transactionDate(request.getTransactionDate() != null ? request.getTransactionDate() : LocalDate.now())
 .approvedBy(autoApply ? currentUser : null)
 .approvedAt(autoApply ? LocalDateTime.now() : null)
 .createdBy(currentUser)
 .build();

 for (TransactionLineRequest lineReq : request.getLines()) {
 Product product = productRepository.findById(lineReq.getProductId())
 .orElseThrow(() -> new BadRequestException("Product not found: " + lineReq.getProductId()));

 WarehouseLocation location = null;
 if (lineReq.getLocationId() != null) {
 location = locationRepository.findById(lineReq.getLocationId()).orElse(null);
 }

 BigDecimal totalCost = lineReq.getUnitCost() != null
 ? lineReq.getUnitCost().multiply(lineReq.getQuantity())
 : null;

 TransactionLine line = TransactionLine.builder()
  .transaction(txn)
 .product(product)
 .quantity(lineReq.getQuantity())
 .unit(lineReq.getUnit())
 .unitCost(lineReq.getUnitCost())
 .totalCost(totalCost)
 .location(location)
 .note(lineReq.getNote())
 .build();

 txn.getLines().add(line);
 }

 StockTransaction saved = transactionRepository.save(txn);

 if (autoApply) {
 for (TransactionLine line : saved.getLines()) {
 updateInventory(saved, line);
 }
 }

 logAction(currentUser.getTenant().getId(), currentUser.getId(),
 type.name(), "stock_transactions", saved.getId(), null, saved.getStatus().name());

  return StockTransactionResponse.from(saved);
 }

 private void validateStockAvailability(Long productId, Long warehouseId,
 Long locationId, BigDecimal requiredQty) {
 InventoryItem item = inventoryItemRepository
 .findByProductIdAndWarehouseIdAndLocationId(productId, warehouseId, locationId)
 .orElseThrow(() -> new BadRequestException("No stock for product ID " + productId));

 if (item.getQuantity().compareTo(requiredQty) < 0) {
 throw new BadRequestException(
 "Insufficient stock for product '" + item.getProduct().getName()
 + "'. Available: " + item.getQuantity() + ", Requested: " + requiredQty);
 }
 }

 private void updateInventory(StockTransaction txn, TransactionLine line) {
 Long warehouseId = txn.getWarehouse().getId();
 Long locationId = line.getLocation() != null ? line.getLocation().getId() : null;

 InventoryItem item = inventoryItemRepository
 .findByProductIdAndWarehouseIdAndLocationId(line.getProduct().getId(), warehouseId, locationId)
 .orElse(null);

 if (txn.getTransactionType() == TransactionType.STOCK_IN) {
 if (item == null) {
 item = InventoryItem.builder()
 .tenant(txn.getTenant())
 .product(line.getProduct())
 .warehouse(txn.getWarehouse())
 .location(line.getLocation())
 .quantity(line.getQuantity())
 .unit(line.getUnit())
 .build();
 } else {
 item.setQuantity(item.getQuantity().add(line.getQuantity()));
 }
 inventoryItemRepository.save(item);
 } else if (txn.getTransactionType() == TransactionType.STOCK_OUT) {
 if (item != null) {
 item.setQuantity(item.getQuantity().subtract(line.getQuantity()));
 inventoryItemRepository.save(item);
 }
 } else if (txn.getTransactionType() == TransactionType.TRANSFER) {
 // Deduct from source warehouse
 if (item != null) {
 item.setQuantity(item.getQuantity().subtract(line.getQuantity()));
 inventoryItemRepository.save(item);
 }
 // Add to destination warehouse
 if (txn.getToWarehouse() != null) {
 InventoryItem destItem = inventoryItemRepository
 .findByProductIdAndWarehouseIdAndLocationId(
 line.getProduct().getId(), txn.getToWarehouse().getId(), null)
 .orElse(null);
 if (destItem == null) {
 destItem = InventoryItem.builder()
 .tenant(txn.getTenant())
 .product(line.getProduct())
 .warehouse(txn.getToWarehouse())
 .quantity(line.getQuantity())
 .unit(line.getUnit())
 .build();
 } else {
 destItem.setQuantity(destItem.getQuantity().add(line.getQuantity()));
 }
 inventoryItemRepository.save(destItem);
 }
 } else if (txn.getTransactionType() == TransactionType.ADJUSTMENT) {
  if (item != null) {
 item.setQuantity(item.getQuantity().add(line.getQuantity()));
 inventoryItemRepository.save(item);
 }
 } else if (txn.getTransactionType() == TransactionType.SALE_OUT) {
 // Sale deduction — same as STOCK_OUT
 if (item != null) {
 item.setQuantity(item.getQuantity().subtract(line.getQuantity()));
 inventoryItemRepository.save(item);
 }
 } else if (txn.getTransactionType() == TransactionType.RETURN_IN) {
 // Return — same as STOCK_IN
 if (item == null) {
 item = InventoryItem.builder()
 .tenant(txn.getTenant())
 .product(line.getProduct())
 .warehouse(txn.getWarehouse())
 .location(line.getLocation())
 .quantity(line.getQuantity())
 .unit(line.getUnit())
 .build();
 } else {
 item.setQuantity(item.getQuantity().add(line.getQuantity()));
 }
  inventoryItemRepository.save(item);
 }
 }

 private void logAction(Long tenantId, Long userId, String action,
 String entityType, Long entityId, String oldVal, String newVal) {
 AuditLog log = AuditLog.builder()
 .tenantId(tenantId)
 .userId(userId)
 .action(action)
 .entityType(entityType)
 .entityId(entityId)
 .oldValue(oldVal)
 .newValue(newVal)
 .build();
 auditLogRepository.save(log);
 }
}
