package com.invenaudit.service;

import com.invenaudit.dto.request.OrderRequest;
import com.invenaudit.dto.response.OrderResponse;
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
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class OrderService {

 private final OrderRepository orderRepository;
 private final OrderItemRepository orderItemRepository;
 private final CustomerRepository customerRepository;
 private final DebtRecordRepository debtRecordRepository;
 private final DebtPaymentRepository debtPaymentRepository;
 private final CashTransactionRepository cashTransactionRepository;
 private final AuditLogRepository auditLogRepository;
 private final StockTransactionRepository stockTransactionRepository;
 private final ProductRepository productRepository;
 private final WarehouseRepository warehouseRepository;
 private final InventoryItemRepository inventoryItemRepository;

 @Transactional(readOnly = true)
 public Page<OrderResponse> getOrders(Long tenantId, Long userId, boolean isSalesRole, Pageable pageable) {
 Page<Order> orders;
 if (isSalesRole && userId != null) {
 orders = orderRepository.findByCreatedById(userId, pageable);
 } else {
 orders = orderRepository.findByTenantId(tenantId, pageable);
 }
 return orders.map(OrderResponse::from);
 }

 @Transactional(readOnly = true)
 public OrderResponse getOrder(UUID externalId, Long tenantId) {
 Order o = orderRepository.findByExternalId(externalId)
 .orElseThrow(() -> new ResourceNotFoundException("Order not found"));
 if (!o.getTenant().getId().equals(tenantId)) {
 throw new ResourceNotFoundException("Order not found");
 }
 return OrderResponse.from(o);
 }

 @Transactional
 public OrderResponse createOrder(OrderRequest request, User currentUser) {
 Tenant tenant = currentUser.getTenant();
 Customer customer = null;
 BigDecimal paidAmount = request.getPaidAmount() != null ? request.getPaidAmount() : BigDecimal.ZERO;
 BigDecimal subtotal = BigDecimal.ZERO;

 // Validate customer
 if (request.getCustomerId() != null) {
 customer = customerRepository.findById(request.getCustomerId())
 .orElseThrow(() -> new BadRequestException("Customer not found"));
 }

 // Calculate totals
 for (OrderRequest.OrderItemRequest itemReq : request.getItems()) {
 BigDecimal itemTotal = itemReq.getUnitPrice().multiply(itemReq.getQuantity());
 if (itemReq.getDiscount() != null) {
 itemTotal = itemTotal.subtract(itemReq.getDiscount());
 }
 subtotal = subtotal.add(itemTotal);
 }
 BigDecimal discountAmount = request.getDiscountAmount() != null ? request.getDiscountAmount() : BigDecimal.ZERO;
 BigDecimal totalAmount = subtotal.subtract(discountAmount);
 BigDecimal debtToAdd = totalAmount.subtract(paidAmount);

 // Check debt limit
 if (customer != null && debtToAdd.compareTo(BigDecimal.ZERO) > 0) {
 DebtRecord dr = debtRecordRepository.findByCustomerId(customer.getId()).orElse(null);
 BigDecimal currentDebt = dr != null ? dr.getTotalDebt() : BigDecimal.ZERO;
 BigDecimal newTotalDebt = currentDebt.add(debtToAdd);
 if (newTotalDebt.compareTo(customer.getDebtLimit()) > 0) {
 throw new BadRequestException("Order exceeds customer debt limit. " +
 "Current: " + currentDebt + ", limit: " + customer.getDebtLimit() +
 ", this order adds: " + debtToAdd);
 }
 }

 // Save order
 Order order = Order.builder()
 .tenant(tenant)
 .customer(customer)
 .subtotal(subtotal)
 .discountAmount(discountAmount)
 .totalAmount(totalAmount)
 .paidAmount(paidAmount)
 .note(request.getNote())
 .createdBy(currentUser)
 .paymentStatus(paidAmount.compareTo(totalAmount) >= 0 ? PaymentStatus.PAID :
 paidAmount.compareTo(BigDecimal.ZERO) > 0 ? PaymentStatus.PARTIAL : PaymentStatus.UNPAID)
 .status(OrderStatus.COMPLETED)
 .orderDate(LocalDateTime.now())
 .build();
 Order saved = orderRepository.save(order);

 // Save order items
 for (OrderRequest.OrderItemRequest itemReq : request.getItems()) {
 Product product = productRepository.findById(itemReq.getProductId())
 .orElseThrow(() -> new BadRequestException("Product not found: " + itemReq.getProductId()));
 BigDecimal itemTotal = itemReq.getUnitPrice().multiply(itemReq.getQuantity());
 if (itemReq.getDiscount() != null) itemTotal = itemTotal.subtract(itemReq.getDiscount());
 OrderItem item = OrderItem.builder()
 .order(saved)
 .product(product)
 .priceTier(PriceTier.valueOf(itemReq.getPriceTier()))
 .unitPrice(itemReq.getUnitPrice())
 .quantity(itemReq.getQuantity())
 .discount(itemReq.getDiscount() != null ? itemReq.getDiscount() : BigDecimal.ZERO)
 .total(itemTotal)
 .build();
 orderItemRepository.save(item);
 saved.getItems().add(item);
 }

 // Deduct inventory via SALE_OUT stock transaction
 Warehouse warehouse = warehouseRepository.findByTenantIdAndIsDeletedFalse(tenant.getId())
 .stream().findFirst()
 .orElseThrow(() -> new BadRequestException("No warehouse found for tenant"));

 StockTransaction saleTxn = StockTransaction.builder()
 .tenant(tenant)
 .warehouse(warehouse)
 .transactionType(TransactionType.SALE_OUT)
 .status(TransactionStatus.APPROVED)
 .referenceNo("ORD-" + saved.getId())
 .note("Auto-created from order ORD-" + saved.getId())
 .transactionDate(LocalDate.now())
 .createdBy(currentUser)
 .build();
 stockTransactionRepository.save(saleTxn);

 for (OrderRequest.OrderItemRequest itemReq : request.getItems()) {
 Product product = productRepository.findById(itemReq.getProductId()).orElseThrow();
 TransactionLine line = TransactionLine.builder()
 .transaction(saleTxn)
 .product(product)
 .quantity(itemReq.getQuantity())
 .unit(product.getBaseUnit())
 .build();
 saleTxn.getLines().add(line);
 // Update inventory directly
 InventoryItem inv = inventoryItemRepository
 .findByProductIdAndWarehouseIdAndLocationId(product.getId(), warehouse.getId(), null)
 .orElse(null);
 if (inv != null) {
 inv.setQuantity(inv.getQuantity().subtract(itemReq.getQuantity()));
 inventoryItemRepository.save(inv);
 }
 }
 stockTransactionRepository.save(saleTxn);

 // Record debt if not fully paid
 if (customer != null && paidAmount.compareTo(totalAmount) < 0) {
 final Customer finalCustomer = customer;
 final Tenant finalTenant = tenant;
 DebtRecord dr = debtRecordRepository.findByCustomerId(finalCustomer.getId())
 .orElseGet(() -> {
 DebtRecord newDr = DebtRecord.builder()
 .customer(finalCustomer).tenant(finalTenant).totalDebt(BigDecimal.ZERO).build();
 return debtRecordRepository.save(newDr);
 });
 dr.setTotalDebt(dr.getTotalDebt().add(debtToAdd));
 debtRecordRepository.save(dr);
 debtPaymentRepository.save(DebtPayment.builder()
 .customer(finalCustomer)
 .order(saved)
 .amount(debtToAdd)
  .note("Auto-recorded debt from order ORD-" + saved.getId())
 .createdBy(currentUser)
 .build());
 }

 // Record cash receipt
 if (paidAmount.compareTo(BigDecimal.ZERO) > 0) {
 cashTransactionRepository.save(CashTransaction.builder()
 .tenant(tenant)
 .transactionType(CashTxnType.RECEIPT)
 .amount(paidAmount)
 .description("Payment for order ORD-" + saved.getId())
 .referenceId(saved.getId())
 .referenceType("ORDER")
 .transactionDate(LocalDate.now())
 .createdBy(currentUser)
 .build());
 }

 logAction(tenant.getId(), currentUser.getId(), "CREATE_ORDER",
 "orders", saved.getId(), null, "COMPLETED");

 return OrderResponse.from(saved);
 }

 @Transactional
 public OrderResponse cancelOrder(UUID externalId, User currentUser) {
 Order o = orderRepository.findByExternalId(externalId)
 .orElseThrow(() -> new ResourceNotFoundException("Order not found"));
 if (o.getStatus() == OrderStatus.CANCELLED) {
 throw new BadRequestException("Order is already cancelled");
 }
 o.setStatus(OrderStatus.CANCELLED);
 o.setCancelledBy(currentUser);
 o.setCancelledAt(LocalDateTime.now());
 orderRepository.save(o);
 logAction(o.getTenant().getId(), currentUser.getId(), "CANCEL_ORDER",
 "orders", o.getId(), "COMPLETED", "CANCELLED");
 return OrderResponse.from(o);
 }

 private void logAction(Long tenantId, Long userId, String action,
 String entityType, Long entityId, String oldVal, String newVal) {
 auditLogRepository.save(AuditLog.builder()
 .tenantId(tenantId)
 .userId(userId)
 .action(action)
 .entityType(entityType)
 .entityId(entityId)
 .oldValue(oldVal)
 .newValue(newVal)
 .build());
 }
}
