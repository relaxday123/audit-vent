package com.invenaudit.service;

import com.invenaudit.dto.request.OrderRequest;
import com.invenaudit.dto.response.OrderResponse;
import com.invenaudit.entity.*;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.*;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class OrderService {

    private static final Logger log = LoggerFactory.getLogger(OrderService.class);

    private final OrderRepository orderRepository;
    private final OrderItemRepository orderItemRepository;
    private final CustomerRepository customerRepository;
    private final DebtRecordRepository debtRecordRepository;
    private final DebtPaymentRepository debtPaymentRepository;
    private final CashTransactionRepository cashTransactionRepository;
    private final AuditLogRepository auditLogRepository;
    private final StockTransactionRepository stockTransactionRepository;
    private final ProductRepository productRepository;
    private final ProductPriceRepository productPriceRepository;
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
        if (request.getItems() == null || request.getItems().isEmpty()) {
            throw new BadRequestException("Order must contain at least one item");
        }

        log.info("Creating order for user {} with {} items", currentUser.getId(), request.getItems().size());
        Tenant tenant = currentUser.getTenant();
        Warehouse warehouse = warehouseRepository.findByTenantIdAndIsDeletedFalse(tenant.getId())
                .stream().findFirst()
                .orElseThrow(() -> new BadRequestException("No warehouse found for tenant"));

        Customer customer = resolveCustomer(request, tenant.getId());
        BigDecimal paidAmount = normalizeMoney(request.getPaidAmount());
        BigDecimal discountAmount = normalizeMoney(request.getDiscountAmount());
        if (paidAmount.compareTo(BigDecimal.ZERO) < 0 || discountAmount.compareTo(BigDecimal.ZERO) < 0) {
            throw new BadRequestException("Paid amount and discount cannot be negative");
        }

        List<ResolvedOrderLine> resolvedLines = new ArrayList<>();
        BigDecimal subtotal = BigDecimal.ZERO;
        for (OrderRequest.OrderItemRequest itemReq : request.getItems()) {
            ResolvedOrderLine line = resolveOrderLine(itemReq, tenant.getId(), warehouse.getId());
            resolvedLines.add(line);
            subtotal = subtotal.add(line.total());
        }

        BigDecimal totalAmount = subtotal.subtract(discountAmount);
        if (totalAmount.compareTo(BigDecimal.ZERO) < 0) {
            throw new BadRequestException("Order discount cannot exceed subtotal");
        }
        if (paidAmount.compareTo(totalAmount) > 0) {
            throw new BadRequestException("Paid amount cannot exceed order total");
        }

        BigDecimal debtToAdd = totalAmount.subtract(paidAmount);
        validateDebtLimit(customer, debtToAdd);

        Order order = Order.builder()
                .tenant(tenant)
                .customer(customer)
                .subtotal(subtotal)
                .discountAmount(discountAmount)
                .totalAmount(totalAmount)
                .paidAmount(paidAmount)
                .note(request.getNote())
                .createdBy(currentUser)
                .paymentStatus(resolvePaymentStatus(paidAmount, totalAmount))
                .status(OrderStatus.COMPLETED)
                .orderDate(LocalDateTime.now())
                .build();
        Order saved = orderRepository.save(order);

        for (ResolvedOrderLine line : resolvedLines) {
            OrderItem item = OrderItem.builder()
                    .order(saved)
                    .product(line.product())
                    .priceTier(line.priceTier())
                    .unitPrice(line.unitPrice())
                    .quantity(line.quantity())
                    .discount(line.discount())
                    .total(line.total())
                    .build();
            orderItemRepository.save(item);
            saved.getItems().add(item);
        }

        StockTransaction saleTxn = StockTransaction.builder()
                .tenant(tenant)
                .warehouse(warehouse)
                .transactionType(TransactionType.SALE_OUT)
                .status(TransactionStatus.APPROVED)
                .referenceNo("ORD-" + saved.getId())
                .note("Auto-created from order ORD-" + saved.getId())
                .transactionDate(LocalDate.now())
                .approvedBy(currentUser)
                .approvedAt(LocalDateTime.now())
                .createdBy(currentUser)
                .build();

        for (ResolvedOrderLine line : resolvedLines) {
            TransactionLine transactionLine = TransactionLine.builder()
                    .transaction(saleTxn)
                    .product(line.product())
                    .quantity(line.quantity())
                    .unit(line.product().getBaseUnit())
                    .build();
            saleTxn.getLines().add(transactionLine);
            deductInventory(line.inventoryItem(), line.quantity());
        }
        stockTransactionRepository.save(saleTxn);

        if (customer != null && debtToAdd.compareTo(BigDecimal.ZERO) > 0) {
            DebtRecord dr = debtRecordRepository.findByCustomerId(customer.getId())
                    .orElseGet(() -> debtRecordRepository.save(DebtRecord.builder()
                            .customer(customer)
                            .tenant(tenant)
                            .totalDebt(BigDecimal.ZERO)
                            .build()));
            dr.setTotalDebt(dr.getTotalDebt().add(debtToAdd));
            debtRecordRepository.save(dr);
            debtPaymentRepository.save(DebtPayment.builder()
                    .customer(customer)
                    .order(saved)
                    .amount(debtToAdd)
                    .note("Auto-recorded debt from order ORD-" + saved.getId())
                    .createdBy(currentUser)
                    .build());
        }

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

        logAction(tenant.getId(), currentUser.getId(), "CREATE_ORDER", "orders", saved.getId(), null, "COMPLETED");
        log.info("Order created successfully: id={}, customer={}, total={}", saved.getId(), customer != null ? customer.getId() : "none", totalAmount);
        return OrderResponse.from(saved);
    }

    @Transactional
    public OrderResponse cancelOrder(UUID externalId, User currentUser) {
        log.info("Cancelling order: {}", externalId);
        Order order = orderRepository.findByExternalId(externalId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));
        if (!order.getTenant().getId().equals(currentUser.getTenant().getId())) {
            throw new ResourceNotFoundException("Order not found");
        }
        if (order.getStatus() == OrderStatus.CANCELLED) {
            throw new BadRequestException("Order is already cancelled");
        }

        Warehouse warehouse = warehouseRepository.findByTenantIdAndIsDeletedFalse(order.getTenant().getId())
                .stream().findFirst()
                .orElseThrow(() -> new BadRequestException("No warehouse found for tenant"));

        StockTransaction returnTxn = StockTransaction.builder()
                .tenant(order.getTenant())
                .warehouse(warehouse)
                .transactionType(TransactionType.RETURN_IN)
                .status(TransactionStatus.APPROVED)
                .referenceNo("CANCEL-ORD-" + order.getId())
                .note("Inventory restored from cancelled order ORD-" + order.getId())
                .transactionDate(LocalDate.now())
                .approvedBy(currentUser)
                .approvedAt(LocalDateTime.now())
                .createdBy(currentUser)
                .build();

        for (OrderItem item : order.getItems()) {
            TransactionLine line = TransactionLine.builder()
                    .transaction(returnTxn)
                    .product(item.getProduct())
                    .quantity(item.getQuantity())
                    .unit(item.getProduct().getBaseUnit())
                    .build();
            returnTxn.getLines().add(line);
            restoreInventory(order.getTenant(), item.getProduct(), warehouse, item.getQuantity());
        }
        stockTransactionRepository.save(returnTxn);

        BigDecimal unpaidAmount = order.getTotalAmount().subtract(order.getPaidAmount());
        if (order.getCustomer() != null && unpaidAmount.compareTo(BigDecimal.ZERO) > 0) {
            DebtRecord dr = debtRecordRepository.findByCustomerId(order.getCustomer().getId())
                    .orElseThrow(() -> new BadRequestException("Debt record not found for cancellation"));
            dr.setTotalDebt(dr.getTotalDebt().subtract(unpaidAmount).max(BigDecimal.ZERO));
            debtRecordRepository.save(dr);
            debtPaymentRepository.save(DebtPayment.builder()
                    .customer(order.getCustomer())
                    .order(order)
                    .amount(unpaidAmount.negate())
                    .note("Debt reversal from cancelled order ORD-" + order.getId())
                    .createdBy(currentUser)
                    .build());
        }

        if (order.getPaidAmount().compareTo(BigDecimal.ZERO) > 0) {
            cashTransactionRepository.save(CashTransaction.builder()
                    .tenant(order.getTenant())
                    .transactionType(CashTxnType.PAYMENT)
                    .amount(order.getPaidAmount())
                    .description("Cash reversal for cancelled order ORD-" + order.getId())
                    .referenceId(order.getId())
                    .referenceType("ORDER_CANCELLATION")
                    .transactionDate(LocalDate.now())
                    .createdBy(currentUser)
                    .build());
        }

        order.setStatus(OrderStatus.CANCELLED);
        order.setCancelledBy(currentUser);
        order.setCancelledAt(LocalDateTime.now());
        orderRepository.save(order);
        logAction(order.getTenant().getId(), currentUser.getId(), "CANCEL_ORDER", "orders", order.getId(), "COMPLETED", "CANCELLED");
        log.info("Order cancelled successfully: {}", externalId);
        return OrderResponse.from(order);
    }

    private Customer resolveCustomer(OrderRequest request, Long tenantId) {
        if (request.getCustomerId() == null) {
            return null;
        }
        Customer customer = customerRepository.findByExternalId(request.getCustomerId())
                .orElseThrow(() -> new BadRequestException("Customer not found"));
        if (!customer.getTenant().getId().equals(tenantId) || Boolean.TRUE.equals(customer.getIsDeleted())) {
            throw new BadRequestException("Customer not found");
        }
        return customer;
    }

    private ResolvedOrderLine resolveOrderLine(OrderRequest.OrderItemRequest itemReq, Long tenantId, Long warehouseId) {
        Product product = productRepository.findByExternalId(itemReq.getProductId())
                .orElseThrow(() -> new BadRequestException("Product not found: " + itemReq.getProductId()));
        if (!product.getTenant().getId().equals(tenantId) || Boolean.TRUE.equals(product.getIsDeleted())) {
            throw new BadRequestException("Product not found: " + itemReq.getProductId());
        }
        if (itemReq.getQuantity() == null || itemReq.getQuantity().compareTo(BigDecimal.ZERO) <= 0) {
            throw new BadRequestException("Quantity must be greater than zero for product " + product.getName());
        }

        PriceTier tier;
        try {
            tier = PriceTier.valueOf(itemReq.getPriceTier());
        } catch (IllegalArgumentException | NullPointerException ex) {
            throw new BadRequestException("Invalid price tier for product " + product.getName());
        }

        ProductPrice productPrice = productPriceRepository.findByProductIdAndTier(product.getId(), tier)
                .orElseGet(() -> createMissingPriceTier(product, tier));
        BigDecimal serverUnitPrice = productPrice.getPrice();
        BigDecimal discount = normalizeMoney(itemReq.getDiscount());
        if (discount.compareTo(BigDecimal.ZERO) < 0) {
            throw new BadRequestException("Discount cannot be negative for product " + product.getName());
        }
        BigDecimal lineTotal = serverUnitPrice.multiply(itemReq.getQuantity()).subtract(discount);
        if (lineTotal.compareTo(BigDecimal.ZERO) < 0) {
            throw new BadRequestException("Line discount cannot exceed line total for product " + product.getName());
        }

        InventoryItem inventoryItem = inventoryItemRepository
                .findByProductIdAndWarehouseIdAndLocationId(product.getId(), warehouseId, null)
                .orElseThrow(() -> new BadRequestException("No stock for product '" + product.getName() + "'"));
        if (inventoryItem.getQuantity().compareTo(itemReq.getQuantity()) < 0) {
            throw new BadRequestException("Insufficient stock for product '" + product.getName()
                    + "'. Available: " + inventoryItem.getQuantity() + ", Requested: " + itemReq.getQuantity());
        }

        return new ResolvedOrderLine(product, tier, serverUnitPrice, itemReq.getQuantity(), discount, lineTotal, inventoryItem);
    }

    private ProductPrice createMissingPriceTier(Product product, PriceTier tier) {
        if (product.getSalePrice() == null || product.getSalePrice().compareTo(BigDecimal.ZERO) <= 0) {
            throw new BadRequestException("Missing price tier " + tier + " for product " + product.getName());
        }

        ProductPrice productPrice = ProductPrice.builder()
                .product(product)
                .tier(tier)
                .price(product.getSalePrice())
                .costPrice(product.getCostPrice())
                .updatedBy(product.getCreatedBy())
                .build();
        return productPriceRepository.save(productPrice);
    }

    private void validateDebtLimit(Customer customer, BigDecimal debtToAdd) {
        if (customer == null && debtToAdd.compareTo(BigDecimal.ZERO) > 0) {
            throw new BadRequestException("Customer is required for unpaid or partially paid orders");
        }
        if (customer != null && debtToAdd.compareTo(BigDecimal.ZERO) > 0) {
            DebtRecord dr = debtRecordRepository.findByCustomerId(customer.getId()).orElse(null);
            BigDecimal currentDebt = dr != null ? dr.getTotalDebt() : BigDecimal.ZERO;
            BigDecimal debtLimit = customer.getDebtLimit() != null ? customer.getDebtLimit() : BigDecimal.ZERO;
            BigDecimal newTotalDebt = currentDebt.add(debtToAdd);
            if (newTotalDebt.compareTo(debtLimit) > 0) {
                throw new BadRequestException("Order exceeds customer debt limit. Current: " + currentDebt
                        + ", limit: " + debtLimit + ", this order adds: " + debtToAdd);
            }
        }
    }

    private void deductInventory(InventoryItem inventoryItem, BigDecimal quantity) {
        if (inventoryItem.getQuantity().compareTo(quantity) < 0) {
            throw new BadRequestException("Insufficient stock for product '" + inventoryItem.getProduct().getName() + "'");
        }
        inventoryItem.setQuantity(inventoryItem.getQuantity().subtract(quantity));
        inventoryItemRepository.save(inventoryItem);
    }

    private void restoreInventory(Tenant tenant, Product product, Warehouse warehouse, BigDecimal quantity) {
        InventoryItem item = inventoryItemRepository
                .findByProductIdAndWarehouseIdAndLocationId(product.getId(), warehouse.getId(), null)
                .orElseGet(() -> InventoryItem.builder()
                        .tenant(tenant)
                        .product(product)
                        .warehouse(warehouse)
                        .quantity(BigDecimal.ZERO)
                        .unit(product.getBaseUnit())
                        .build());
        item.setQuantity(item.getQuantity().add(quantity));
        inventoryItemRepository.save(item);
    }

    private PaymentStatus resolvePaymentStatus(BigDecimal paidAmount, BigDecimal totalAmount) {
        if (paidAmount.compareTo(totalAmount) >= 0) {
            return PaymentStatus.PAID;
        }
        return paidAmount.compareTo(BigDecimal.ZERO) > 0 ? PaymentStatus.PARTIAL : PaymentStatus.UNPAID;
    }

    private BigDecimal normalizeMoney(BigDecimal amount) {
        return amount != null ? amount : BigDecimal.ZERO;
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

    private record ResolvedOrderLine(
            Product product,
            PriceTier priceTier,
            BigDecimal unitPrice,
            BigDecimal quantity,
            BigDecimal discount,
            BigDecimal total,
            InventoryItem inventoryItem
    ) {
    }
}
