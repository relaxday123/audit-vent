package com.invenaudit.config;

import com.invenaudit.entity.*;
import com.invenaudit.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Set;

@Component
@RequiredArgsConstructor
public class DataSeeder implements CommandLineRunner {

 private final RoleRepository roleRepository;
 private final TenantRepository tenantRepository;
 private final UserRepository userRepository;
 private final PasswordEncoder passwordEncoder;
 private final WarehouseRepository warehouseRepository;
 private final ProductRepository productRepository;
 private final InventoryItemRepository inventoryItemRepository;
 private final CustomerRepository customerRepository;
 private final DebtRecordRepository debtRecordRepository;
 private final OrderRepository orderRepository;
 private final OrderItemRepository orderItemRepository;
 private final CashTransactionRepository cashTransactionRepository;
 private final SalaryConfigRepository salaryConfigRepository;
 private final CommissionConfigRepository commissionConfigRepository;
 private final ProductPriceRepository productPriceRepository;
 private final AuditLogRepository auditLogRepository;
 private final SupplierRepository supplierRepository;
 private final CategoryRepository categoryRepository;

 @Override
 public void run(String... args) {
 seedRoles();
 seedTenantAndUsers();
 seedMissingUsers();
 }

 private void seedRoles() {
 if (roleRepository.count() == 0) {
 roleRepository.save(Role.builder().name("ADMIN").description("System administrator — full access").build());
 roleRepository.save(Role.builder().name("ACCOUNTANT").description("Accountant — manage inventory, accounting, payroll").build());
 roleRepository.save(Role.builder().name("SALES").description("Sales staff — create orders, view own data").build());
 roleRepository.save(Role.builder().name("WAREHOUSE").description("Warehouse staff — stock operations").build());
 roleRepository.save(Role.builder().name("AUDITOR").description("Auditor — view audit sessions").build());
 }
 }

 private void seedTenantAndUsers() {
 if (tenantRepository.count() == 0) {
 Tenant tenant = tenantRepository.save(Tenant.builder()
 .name("Công Ty TNHH InvenAudit Việt Nam")
 .taxCode("0123456789")
 .address("123 Đường Nguyễn Trãi, Quận 1, TP.HCM")
 .build());

 // ─── USERS ────────────────────────────────────────────────────────────────
 Role adminRole = roleRepository.findByName("ADMIN").orElse(null);
 Role acctRole = roleRepository.findByName("ACCOUNTANT").orElse(null);
 Role salesRole = roleRepository.findByName("SALES").orElse(null);
 Role warehouseRole = roleRepository.findByName("WAREHOUSE").orElse(null);
 Role auditorRole = roleRepository.findByName("AUDITOR").orElse(null);

 User admin = createUserIfNotExists("admin@invenaudit.com", "admin123",
 "Nguyễn Văn Admin", Set.of(adminRole), tenant);

 User accountant = createUserIfNotExists("accountant@invenaudit.com", "acct123",
 "Trần Thị Kế Toán", Set.of(acctRole), tenant);

 User sales = createUserIfNotExists("sales@invenaudit.com", "sales123",
 "Lê Minh Sales", Set.of(salesRole), tenant);

 createUserIfNotExists("warehouse@invenaudit.com", "wh123",
 "Phạm Văn Kho", Set.of(warehouseRole), tenant);

 createUserIfNotExists("auditor@invenaudit.com", "audit123",
 "Đỗ Thị Kiểm Kê", Set.of(auditorRole), tenant);

 // ─── WAREHOUSES ─────────────────────────────────────────────────────────
 Warehouse wh1 = warehouseRepository.save(Warehouse.builder()
 .tenant(tenant).name("Kho Chính").code("WH-001")
 .address("123 Đường Nguyễn Trãi, Quận 1, TP.HCM").build());
 Warehouse wh2 = warehouseRepository.save(Warehouse.builder()
 .tenant(tenant).name("Kho Phụ").code("WH-002")
 .address("456 Đường Lê Lợi, Quận 3, TP.HCM").build());

 // ─── CATEGORIES ──────────────────────────────────────────────────────────
 Category cat1 = saveCategory(tenant, null, "Thực Phẩm");
 Category cat2 = saveCategory(tenant, null, "Đồ Gia Dụng");
 Category cat3 = saveCategory(tenant, cat1, "Bánh Kẹo");
 Category cat4 = saveCategory(tenant, cat1, "Đồ Uống");

 // ─── SUPPLIERS ───────────────────────────────────────────────────────────
 Supplier sup1 = supplierRepository.save(com.invenaudit.entity.Supplier.builder()
 .tenant(tenant).name("Công Ty TNHH Thực Phẩm Sạch").code("SUP-001")
 .phone("0901234567").email("contact@thucphamsach.vn")
 .address("11 Đường Số 1, Bình Thạnh, TP.HCM").contactName("Mrs. Lan").build());
 Supplier sup2 = supplierRepository.save(com.invenaudit.entity.Supplier.builder()
 .tenant(tenant).name("Nhà Phân Phối Đồ Gia Dụng ABC").code("SUP-002")
 .phone("0909876543").email("sales@abcdogiadung.vn")
 .address("88 Đường Trần Hưng Đạo, Quận 5, TP.HCM").contactName("Mr. Nam").build());

 // ─── PRODUCTS + PRICES + INVENTORY ────────────────────────────────────────
 Product p1 = createProduct(tenant, "Sữa tươi Vinamilk 180ml", "VIN-001", "8934578012345",
 "chai", cat4, new BigDecimal("6.50"), new BigDecimal("12.000"), BigDecimal.valueOf(5), 500, wh1);
 Product p2 = createProduct(tenant, "Bánh Oreo 133g", "ORE-001", "8934578012346",
 "gói", cat3, new BigDecimal("5.00"), new BigDecimal("18.000"), BigDecimal.valueOf(10), 200, wh1);
 Product p3 = createProduct(tenant, "Nước ngọt Coca Cola 330ml", "COC-001", "8934578012347",
 "lon", cat4, new BigDecimal("4.00"), new BigDecimal("10.000"), BigDecimal.valueOf(20), 300, wh1);
 Product p4 = createProduct(tenant, "Gạo ST25 5kg", "GAS-001", "8934578012348",
 "bao", cat1, new BigDecimal("45.00"), new BigDecimal("120.000"), BigDecimal.valueOf(5), 80, wh2);
 Product p5 = createProduct(tenant, "Nước mắm Nam Ngư 500ml", "NMM-001", "8934578012349",
 "chai", cat1, new BigDecimal("12.00"), new BigDecimal("28.000"), BigDecimal.valueOf(5), 150, wh1);
 Product p6 = createProduct(tenant, "Bột giặt OMO 4.5kg", "OMO-001", "8934578012350",
 "túi", cat2, new BigDecimal("28.00"), new BigDecimal("85.000"), BigDecimal.valueOf(3), 100, wh2);
 // Low-stock product (below minStockQty to demo alerts)
 Product p7 = createProduct(tenant, "Cà phê G7 3in1 10 gói", "G7-001", "8934578012351",
 "gói", cat1, new BigDecimal("3.00"), new BigDecimal("15.000"), BigDecimal.valueOf(50), 10, wh1);

 // ─── CUSTOMERS ───────────────────────────────────────────────────────────
 Customer c1 = customerRepository.save(Customer.builder()
 .tenant(tenant).name("Trung Tâm Thương Mại ABC").phone("0911234567")
 .email("ttmabc@gmail.com").address("999 Đường Cách Mạng Tháng 8, Q.10, TP.HCM")
 .debtLimit(new BigDecimal("50000000")).build());
 Customer c2 = customerRepository.save(Customer.builder()
 .tenant(tenant).name("Cửa Hàng Tiện Lợi Minh").phone("0912234567")
 .email("minhstore@yahoo.com").address("22 Đường Hoàng Văn Thụ, Phú Nhuận, TP.HCM")
 .debtLimit(new BigDecimal("20000000")).build());
 Customer c3 = customerRepository.save(Customer.builder()
 .tenant(tenant).name("Siêu Thị Nhỏ Bình").phone("0913234567")
 .email("sieuthibinh@gmail.com").address("77 Đường Lê Đại Hành, Q.11, TP.HCM")
 .debtLimit(new BigDecimal("100000000")).build());

 // Debt records
 debtRecordRepository.save(DebtRecord.builder().customer(c1).tenant(tenant)
 .totalDebt(new BigDecimal("12500000")).build());
 debtRecordRepository.save(DebtRecord.builder().customer(c2).tenant(tenant)
 .totalDebt(new BigDecimal("3500000")).build());
 debtRecordRepository.save(DebtRecord.builder().customer(c3).tenant(tenant)
 .totalDebt(BigDecimal.ZERO).build());

 // ─── SAMPLE ORDERS (for demo/testing) ────────────────────────────────────
 createSampleOrders(tenant, admin, accountant, sales, c1, c2, p1, p2, p3, p4, p5);

 // ─── CASH TRANSACTIONS ───────────────────────────────────────────────────
 cashTransactionRepository.save(CashTransaction.builder()
 .tenant(tenant).transactionType(CashTxnType.RECEIPT).amount(new BigDecimal("8500000"))
 .description("Thu tiền bán hàng ngày 14/04/2026").transactionDate(LocalDate.now().minusDays(1))
 .createdBy(admin).build());
 cashTransactionRepository.save(CashTransaction.builder()
 .tenant(tenant).transactionType(CashTxnType.PAYMENT).amount(new BigDecimal("1200000"))
 .description("Chi phí vận chuyển").transactionDate(LocalDate.now().minusDays(1))
 .createdBy(accountant).build());
 cashTransactionRepository.save(CashTransaction.builder()
 .tenant(tenant).transactionType(CashTxnType.RECEIPT).amount(new BigDecimal("3500000"))
 .description("Thu công nợ - Cửa Hàng Tiện Lợi Minh").transactionDate(LocalDate.now())
 .createdBy(sales).build());

 // ─── SALARY / COMMISSION CONFIGS ─────────────────────────────────────────
 salaryConfigRepository.save(SalaryConfig.builder()
 .user(admin).tenant(tenant).baseSalary(new BigDecimal("25000000")).build());
 salaryConfigRepository.save(SalaryConfig.builder()
 .user(accountant).tenant(tenant).baseSalary(new BigDecimal("18000000")).build());
 salaryConfigRepository.save(SalaryConfig.builder()
 .user(sales).tenant(tenant).baseSalary(new BigDecimal("12000000")).build());
 commissionConfigRepository.save(CommissionConfig.builder()
 .user(admin).tenant(tenant).commissionRate(new BigDecimal("0.0000")).build());
 commissionConfigRepository.save(CommissionConfig.builder()
 .user(accountant).tenant(tenant).commissionRate(new BigDecimal("0.0100")).build());
 commissionConfigRepository.save(CommissionConfig.builder()
 .user(sales).tenant(tenant).commissionRate(new BigDecimal("0.0250")).build());

 }
 }

 private void seedMissingUsers() {
 if (tenantRepository.count() == 0) return;
 Tenant tenant = tenantRepository.findAll().get(0);
 Role warehouseRole = roleRepository.findByName("WAREHOUSE").orElse(null);
 Role auditorRole = roleRepository.findByName("AUDITOR").orElse(null);
 createUserIfNotExists("warehouse@invenaudit.com", "wh123",
 "Phạm Văn Kho", Set.of(warehouseRole), tenant);
 createUserIfNotExists("auditor@invenaudit.com", "audit123",
 "Đỗ Thị Kiểm Kê", Set.of(auditorRole), tenant);
 }

 // ─── HELPERS ──────────────────────────────────────────────────────────────

 private User createUserIfNotExists(String email, String password, String fullName,
 Set<Role> roles, Tenant tenant) {
 if (userRepository.existsByEmail(email)) return userRepository.findByEmail(email).orElseThrow();
 return userRepository.save(User.builder()
 .tenant(tenant).email(email)
 .passwordHash(passwordEncoder.encode(password))
 .fullName(fullName).roles(roles).build());
 }

 private Category saveCategory(Tenant tenant, Category parent, String name) {
 return categoryRepository.save(Category.builder()
 .tenant(tenant).parent(parent).name(name)
 .code(name.toUpperCase().replace(" ", "-")).build());
 }

 private Product createProduct(Tenant tenant, String name, String sku, String barcode,
 String baseUnit, Category cat, BigDecimal costPrice, BigDecimal salePrice,
 BigDecimal minStock, int qty, Warehouse wh) {
 Product p = productRepository.save(Product.builder()
 .tenant(tenant).name(name).sku(sku).barcode(barcode)
 .baseUnit(baseUnit).category(cat)
 .costPrice(costPrice).salePrice(salePrice)
 .minStockQty(minStock).build());
 // Seed product prices
 productPriceRepository.save(ProductPrice.builder()
 .product(p).tier(PriceTier.RETAIL).price(salePrice).costPrice(costPrice).build());
 productPriceRepository.save(ProductPrice.builder()
 .product(p).tier(PriceTier.WHOLESALE)
 .price(salePrice.multiply(new BigDecimal("0.90"))).costPrice(costPrice).build());
 productPriceRepository.save(ProductPrice.builder()
 .product(p).tier(PriceTier.BULK)
 .price(salePrice.multiply(new BigDecimal("0.80"))).costPrice(costPrice).build());
 // Inventory
 inventoryItemRepository.save(InventoryItem.builder()
 .tenant(tenant).product(p).warehouse(wh)
 .quantity(new BigDecimal(qty)).unit(baseUnit).build());
 return p;
 }

 private void createSampleOrders(Tenant tenant, User admin, User accountant,
 User sales, Customer c1, Customer c2, Product p1, Product p2,
 Product p3, Product p4, Product p5) {
 // Order 1 — fully paid, by SALES
 Order o1 = orderRepository.save(Order.builder()
 .tenant(tenant).customer(c1).createdBy(sales)
 .status(OrderStatus.COMPLETED).paymentStatus(PaymentStatus.PAID)
 .subtotal(new BigDecimal("540000")).discountAmount(new BigDecimal("0"))
 .totalAmount(new BigDecimal("540000")).paidAmount(new BigDecimal("540000"))
 .orderDate(LocalDateTime.now().minusDays(3)).build());
 orderItemRepository.save(OrderItem.builder().order(o1).product(p1)
 .priceTier(PriceTier.RETAIL).unitPrice(new BigDecimal("12000")).quantity(new BigDecimal("20"))
 .total(new BigDecimal("240000")).build());
 orderItemRepository.save(OrderItem.builder().order(o1).product(p2)
 .priceTier(PriceTier.RETAIL).unitPrice(new BigDecimal("18000")).quantity(new BigDecimal("10"))
 .total(new BigDecimal("180000")).discount(new BigDecimal("0")).build());
 orderItemRepository.save(OrderItem.builder().order(o1).product(p3)
 .priceTier(PriceTier.RETAIL).unitPrice(new BigDecimal("10000")).quantity(new BigDecimal("12"))
 .total(new BigDecimal("120000")).build());
 cashTransactionRepository.save(CashTransaction.builder()
 .tenant(tenant).transactionType(CashTxnType.RECEIPT)
 .amount(new BigDecimal("540000")).description("Thanh toán đơn hàng ORD-1")
 .referenceId(o1.getId()).referenceType("ORDER")
 .transactionDate(LocalDate.now().minusDays(3)).createdBy(sales).build());

 // Order 2 — partial payment (debt demo), by SALES
 Order o2 = orderRepository.save(Order.builder()
 .tenant(tenant).customer(c2).createdBy(sales)
 .status(OrderStatus.COMPLETED).paymentStatus(PaymentStatus.PARTIAL)
 .subtotal(new BigDecimal("850000")).discountAmount(new BigDecimal("50000"))
 .totalAmount(new BigDecimal("800000")).paidAmount(new BigDecimal("450000"))
 .orderDate(LocalDateTime.now().minusDays(1)).build());
 orderItemRepository.save(OrderItem.builder().order(o2).product(p4)
 .priceTier(PriceTier.RETAIL).unitPrice(new BigDecimal("120000")).quantity(new BigDecimal("5"))
 .total(new BigDecimal("600000")).build());
 orderItemRepository.save(OrderItem.builder().order(o2).product(p5)
 .priceTier(PriceTier.RETAIL).unitPrice(new BigDecimal("28000")).quantity(new BigDecimal("5"))
 .total(new BigDecimal("140000")).discount(new BigDecimal("50000")).build());
 orderItemRepository.save(OrderItem.builder().order(o2).product(p3)
 .priceTier(PriceTier.WHOLESALE).unitPrice(new BigDecimal("9000")).quantity(new BigDecimal("20"))
 .total(new BigDecimal("180000")).build());
 cashTransactionRepository.save(CashTransaction.builder()
 .tenant(tenant).transactionType(CashTxnType.RECEIPT)
 .amount(new BigDecimal("450000")).description("Thanh toán một phần đơn ORD-2")
 .referenceId(o2.getId()).referenceType("ORDER")
 .transactionDate(LocalDate.now().minusDays(1)).createdBy(sales).build());

 // Order 3 — unpaid (full debt demo), by ADMIN
 Order o3 = orderRepository.save(Order.builder()
 .tenant(tenant).customer(c1).createdBy(admin)
 .status(OrderStatus.COMPLETED).paymentStatus(PaymentStatus.UNPAID)
 .subtotal(new BigDecimal("1000000")).discountAmount(new BigDecimal("0"))
 .totalAmount(new BigDecimal("1000000")).paidAmount(BigDecimal.ZERO)
 .note("Giao hàng cuối tháng, thanh toán sau").orderDate(LocalDateTime.now()).build());
 orderItemRepository.save(OrderItem.builder().order(o3).product(p1)
 .priceTier(PriceTier.WHOLESALE).unitPrice(new BigDecimal("10800")).quantity(new BigDecimal("50"))
 .total(new BigDecimal("540000")).build());
 orderItemRepository.save(OrderItem.builder().order(o3).product(p2)
 .priceTier(PriceTier.BULK).unitPrice(new BigDecimal("14400")).quantity(new BigDecimal("25"))
 .total(new BigDecimal("360000")).build());
 orderItemRepository.save(OrderItem.builder().order(o3).product(p3)
 .priceTier(PriceTier.WHOLESALE).unitPrice(new BigDecimal("9000")).quantity(new BigDecimal("20"))
 .total(new BigDecimal("180000")).build());
 }
}
