# task.md — InvenAudit v2 Task List

> Generated: 2026-04-15. Ordered by priority and dependency. Each task is independent unless noted.
> Status key: `[ ]` = not started, `[~]` = in progress, `[x]` = done

---

## Phase 0 — Bug Fixes (Do First)

### Backend
- [ ] **P0-BE-01** Fix `StockTransactionService.getStock()` — when `warehouseId` is null, call `findByTenantId(tenantId)` instead of `findByTenantIdAndProductId(tenantId, null)`
- [ ] **P0-BE-02** Add `SALES` role seed to `DataSeeder.java`
- [ ] **P0-BE-03** Add `SALE_OUT` and `RETURN_IN` values to `TransactionType` Java enum and PostgreSQL `stock_txn_type`

### Mobile
- [ ] **P0-MOB-01** `StockInFormScreen` — wire Save button to call `ApiService.createStockIn()` with form data; on offline, write to `LocalSyncQueue`
- [ ] **P0-MOB-02** `StockOutFormScreen` — same as P0-MOB-01 but for `ApiService.createStockOut()`
- [ ] **P0-MOB-03** `StockInListScreen` — replace placeholder with real fetch from `ApiService.getStockInTransactions()`; display reference no., date, status, item count
- [ ] **P0-MOB-04** `StockOutListScreen` — same as P0-MOB-03 for stock-out
- [ ] **P0-MOB-05** `SyncManager._parsePayload()` — implement serialization of `LocalTransactions` + `LocalTransactionLines` into the JSON payload expected by the stock-in/out API
- [ ] **P0-MOB-06** `ProductFormScreen` edit mode — when `productId != null`, load product via API and pre-populate all form fields (name, barcode, sku, baseUnit, costPrice, salePrice, description)
- [ ] **P0-MOB-07** `AppConstants.baseUrl` — detect Android emulator (`Platform.isAndroid && !kIsWeb`) and use `http://10.0.2.2:8080/api/v1`
- [ ] **P0-MOB-08** `AuditFormScreen` — replace warehouse text input with a dropdown fetched from `ApiService.getWarehouses()`
- [ ] **P0-MOB-09** `ScannerScreen` "Create" button — navigate to `ProductFormScreen` with barcode pre-filled

---

## Week 2 — Database + Core Entities

### Database / Migration
- [ ] **W2-DB-01** Apply DDL for `product_prices` table + `price_tier` enum
- [ ] **W2-DB-02** Apply DDL for `customers` table
- [ ] **W2-DB-03** Apply DDL for `debt_records` + `debt_payments` tables
- [ ] **W2-DB-04** Apply DDL for `orders` + `order_items` tables + enums
- [ ] **W2-DB-05** Apply DDL for `order_returns` + `order_return_items` tables
- [ ] **W2-DB-06** Apply DDL for `cash_transactions` table + `cash_txn_type` enum
- [ ] **W2-DB-07** Apply DDL for `salary_configs`, `commission_configs`, `payroll_records` tables
- [ ] **W2-DB-08** Alter `stock_txn_type` to add `SALE_OUT`, `RETURN_IN`
- [ ] **W2-DB-09** Migrate existing product `sale_price` → seed one `product_prices` row (RETAIL) per product

### Backend — New Entities & Repos
- [ ] **W2-BE-01** Create `ProductPrice` entity + `PriceTier` enum + `ProductPriceRepository`
- [ ] **W2-BE-02** Create `Customer` entity + `CustomerRepository`
- [ ] **W2-BE-03** Create `DebtRecord` entity + `DebtPayment` entity + repositories
- [ ] **W2-BE-04** Create `Order` entity + `OrderItem` entity + `OrderStatus` + `PaymentStatus` enums + repositories
- [ ] **W2-BE-05** Create `OrderReturn` + `OrderReturnItem` entities + repositories
- [ ] **W2-BE-06** Create `CashTransaction` entity + `CashTxnType` enum + repository
- [ ] **W2-BE-07** Create `SalaryConfig` + `CommissionConfig` + `PayrollRecord` entities + repositories
- [ ] **W2-BE-08** Implement `ProductPriceService` + `ProductPriceController`: `GET/POST /api/v1/products/{id}/prices`
- [ ] **W2-BE-09** Implement `CustomerService` + `CustomerController`: full CRUD + unique phone validation
- [ ] **W2-BE-10** Update `DataSeeder.java`: seed SALES role + sample customer + sample product prices (RETAIL/WHOLESALE/BULK for each seeded product)

---

## Week 3 — Inventory Hardening + Product Import

- [ ] **W3-BE-01** `StockTransactionService` — remove draft/approval flow for `STOCK_IN`; auto-apply inventory increase on creation (rule IN-02: immutable)
- [ ] **W3-BE-02** `StockTransactionService.createStockOut()` — enforce stock-availability check before creating; return 422 with product name if insufficient (rule IN-05)
- [ ] **W3-BE-03** `StockTransactionService.createAdjustment()` — require `reason` field; reject if null/blank (rule IN-07)
- [ ] **W3-BE-04** Implement `ExcelImportService` + `POST /api/v1/products/import` — accept multipart `.xlsx`, parse with Apache POI, validate (unique barcode/sku), bulk-insert products with RETAIL price tier
- [ ] **W3-BE-05** Implement `GET /api/v1/logs` — paginated `audit_log` viewer, filterable by `entity_type` and date range (Admin, Accountant only)
- [ ] **W3-MOB-01** Bump Drift DB schema from version 1 → 2: add `LocalOrders`, `LocalOrderItems`, `LocalCustomers`, `LocalDebts` tables; write `MigrationStrategy`
- [ ] **W3-MOB-02** Add `file_picker` dependency to `pubspec.yaml` for Excel import on mobile (Admin triggers import from mobile → uploads file to backend)

---

## Week 4 — Sales / POS Module

### Backend
- [ ] **W4-BE-01** Implement `OrderService.createOrder()`:
  - Validate: product exists, sufficient stock per item
  - Validate: customer debt limit not exceeded (if customer_id provided)
  - Persist `orders` + `order_items`
  - Create `SALE_OUT` stock_transaction + transaction_lines (atomic, same DB transaction)
  - If `paid_amount < total_amount` and `customer_id != null`: upsert `debt_records`, insert `debt_payments`
  - Insert `cash_transactions` RECEIPT for `paid_amount` (if > 0)
  - Insert `audit_log` entry
- [ ] **W4-BE-02** Implement `OrderController`:
  - `POST /api/v1/orders`
  - `GET /api/v1/orders` — paginated; SALES role filtered to `created_by = currentUser`
  - `GET /api/v1/orders/{id}`
  - `DELETE /api/v1/orders/{id}` — Admin only; set `status = CANCELLED`; restore inventory via `RETURN_IN` stock_transaction
- [ ] **W4-BE-03** Implement `OrderReturnService.createReturn()`:
  - Create `order_returns` + `order_return_items`
  - Create `RETURN_IN` stock_transaction
  - If order had debt (`debt_amount > 0`): reduce `debt_records.total_debt` proportionally
  - Insert `audit_log` entry
- [ ] **W4-BE-04** Implement `POST /api/v1/orders/{id}/returns`

### Mobile
- [ ] **W4-MOB-01** Create `POSScreen`:
  - Barcode scan (tap scanner icon) or product search to add items
  - For each item: select price tier (lẻ/sỉ/sỉ lớn), edit quantity
  - Global discount input (% or VND)
  - Optional customer selection (search or create inline)
  - Payment mode: "Thanh toán ngay" or "Ghi công nợ"
  - Confirm → call `ApiService.createOrder()` or save to `LocalSyncQueue`
- [ ] **W4-MOB-02** Create `OrderListScreen` — paginated list, filter by date range, show status badge
- [ ] **W4-MOB-03** Create `OrderDetailScreen` — show items, prices, discount, total, payment status, return button
- [ ] **W4-MOB-04** Create `OrderReturnScreen` — select items to return, confirm
- [ ] **W4-MOB-05** Add `ApiService` methods: `createOrder()`, `getOrders()`, `getOrder()`, `cancelOrder()`, `createReturn()`
- [ ] **W4-MOB-06** Add POS tab to bottom navigation (index 1); reorder tabs per v2 nav structure in `app_router.dart` and `MainShell`

---

## Week 5 — Customer Management + Debt Module

### Backend
- [ ] **W5-BE-01** `CustomerController` — add `GET /api/v1/customers/{id}/orders` (order history, paginated)
- [ ] **W5-BE-02** `CustomerController` — add `GET /api/v1/customers/{id}/debt` (debt balance + payment history)
- [ ] **W5-BE-03** Implement `DebtService.recordPayment()`: validate amount ≤ current debt; decrement `debt_records.total_debt`; insert `debt_payments`; insert `cash_transactions` RECEIPT; insert `audit_log`
- [ ] **W5-BE-04** Implement `DebtController`: `POST /api/v1/debt/payment`, `GET /api/v1/debt`, `GET /api/v1/debt/{customerId}`
- [ ] **W5-BE-05** Add `debtWarningPercent` to `CustomerResponse` DTO — computed as `(total_debt / debt_limit) * 100`

### Mobile
- [ ] **W5-MOB-01** Create `CustomerListScreen` — search by name/phone, show debt balance badge
- [ ] **W5-MOB-02** Create `CustomerFormScreen` — create/edit customer (name, phone, email, address, debt limit)
- [ ] **W5-MOB-03** Create `CustomerDetailScreen` — profile, purchase history list, current debt balance with warning indicator
- [ ] **W5-MOB-04** Create `DebtListScreen` — list all customers with debt > 0, sorted by amount
- [ ] **W5-MOB-05** Create `DebtPaymentScreen` — customer selector, amount input, note field, confirm
- [ ] **W5-MOB-06** Add `ApiService` methods: `getCustomers()`, `createCustomer()`, `updateCustomer()`, `getCustomerDebt()`, `recordDebtPayment()`
- [ ] **W5-MOB-07** Add Customers tab to bottom navigation

---

## Week 6 — Accounting + Payroll

### Backend
- [ ] **W6-BE-01** Implement `AccountingService`: `createReceipt()`, `createPayment()`, `getCashbook()` (paginated, date range), `getFinancialSummary()` (total in, total out, net balance)
- [ ] **W6-BE-02** Implement `AccountingController`: `POST /accounting/receipts`, `POST /accounting/payments`, `GET /accounting/cashbook`, `GET /reports/finance`
- [ ] **W6-BE-03** Implement `PayrollService.calculatePayroll(userId, periodStart, periodEnd)`:
  - Sum `orders.total_amount` where `created_by = userId` and `payment_status IN ('PAID', 'PARTIAL')` and `order_date BETWEEN periodStart AND periodEnd`
  - Lookup `commission_configs.commission_rate` for user
  - Lookup `salary_configs.base_salary` for user
  - Compute `commission_amount`, `total_salary`
  - Insert `payroll_records` (unconfirmed)
- [ ] **W6-BE-04** Implement `PayrollController`: `POST /payroll/salary-config`, `POST /payroll/commission-config`, `POST /payroll/calculate`, `GET /payroll` (SALES filtered to own row), `POST /payroll/{id}/confirm` (Accountant)

### Mobile
- [ ] **W6-MOB-01** Create `CashbookScreen` — date range filter, running balance, grouped by date
- [ ] **W6-MOB-02** Create `CashTransactionFormScreen` — type (RECEIPT/PAYMENT), amount, description, date
- [ ] **W6-MOB-03** Create `PayrollScreen` — table: employee, period, base salary, revenue, commission, total; Accountant sees all, Sales sees own row
- [ ] **W6-MOB-04** Create `PayrollConfigScreen` — list employees, edit base salary + commission rate inline
- [ ] **W6-MOB-05** Add `ApiService` methods: `createReceipt()`, `createPayment()`, `getCashbook()`, `getFinancialReport()`, `calculatePayroll()`, `getPayroll()`, `saveSalaryConfig()`, `saveCommissionConfig()`

---

## Week 7 — Dashboard + Reports + Exports

### Backend
- [ ] **W7-BE-01** Implement `DashboardService.getSummary()`: today revenue, total outstanding debt, low-stock count, sales count today, top-5 products by revenue this month
- [ ] **W7-BE-02** Implement `GET /api/v1/dashboard`
- [ ] **W7-BE-03** Implement `GET /api/v1/reports/sales` — revenue by user + period, sortable
- [ ] **W7-BE-04** Implement `GET /api/v1/reports/transactions/export` — Excel export using Apache POI
- [ ] **W7-BE-05** Implement `GET /api/v1/reports/sales/export` — Excel export for sales report
- [ ] **W7-BE-06** Implement `GET /api/v1/audit-sessions/{id}/export` — Excel export for audit session discrepancy report

### Mobile
- [ ] **W7-MOB-01** Create `DashboardScreen` using `fl_chart`:
  - Summary cards: today revenue, total debt, low-stock alert count
  - Bar chart: daily revenue for last 7 days
  - Pie chart: inventory distribution by top categories
- [ ] **W7-MOB-02** Set Dashboard as default tab (index 0) in `app_router.dart`
- [ ] **W7-MOB-03** Create `SalesReportScreen` — revenue by employee, date range picker, total
- [ ] **W7-MOB-04** Wire all "Export Excel" buttons → call backend export endpoint → save file via `path_provider` → open with `open_file`
- [ ] **W7-MOB-05** Create `AuditLogScreen` — paginated audit log list, filter by entity type
- [ ] **W7-MOB-06** Add `open_file` + `path_provider` to `pubspec.yaml`

---

## Week 8 — Security, Testing & Deploy

- [ ] **W8-01** Replace Drift native SQLite driver with `sqflite_sqlcipher`; store encryption key in `flutter_secure_storage` (SRS NFR security requirement)
- [ ] **W8-02** `flutter analyze` — fix all warnings and lint errors
- [ ] **W8-03** Add DB indexes from `design.md` Section 3 to PostgreSQL (products, orders, inventory, audit_log)
- [ ] **W8-04** Write integration tests for the full sales flow: create customer → create order → check inventory deducted → record payment → verify debt reduced
- [ ] **W8-05** Write integration tests for payroll: create orders (paid) → calculate payroll → verify commission math
- [ ] **W8-06** Update `docker-compose.yml` — add env vars for any new configuration keys
- [ ] **W8-07** Set up GitHub Actions CI: `mvn test` on push to main; `flutter test` on push
- [ ] **W8-08** Deploy backend to VPS/Railway; run `docker compose up -d --build`
- [ ] **W8-09** Smoke test on real Android device: full POS flow, stock-in, report export, debt payment

---

## Deferred (v3)

- [ ] **V3-01** Firebase Cloud Messaging push notifications (low-stock alerts, debt warnings)
- [ ] **V3-02** AI inventory forecasting using Anthropic SDK (`package.json` dep already present)
- [ ] **V3-03** Misa / Fast accounting system integration
- [ ] **V3-04** Biometric login (Face ID / fingerprint) — `local_auth` Flutter package
- [ ] **V3-05** `POST /api/v1/auth/change-password` + forgot-password email OTP flow
- [ ] **V3-06** Multi-warehouse transfer UI (backend done; mobile screen missing)

---

## PM Review Addendum — E2E Stabilization

> Added after whole-project review. Use this addendum with `e2e_flow_review.md`, `developer_backlog.md`, and `qa_uat_test_plan.md`.

### P0 — Data integrity and production blockers

- [ ] **PM-P0-01** Harden POS order creation: backend resolves price from product tier, validates tenant/product/customer/stock, prevents negative inventory, and persists order/inventory/debt/cash/audit side effects atomically.
- [ ] **PM-P0-02** Complete order cancellation/return side effects: restore inventory, reverse or adjust cashbook, reduce debt where applicable, update reports/dashboard/payroll treatment, and write audit log.
- [ ] **PM-P0-03** Align stock-in with v2 rule: stock-in auto-applies inventory immediately and is immutable after creation.
- [ ] **PM-P0-04** Remove duplicate sample order seeding and make demo seed data idempotent.
- [ ] **PM-P0-05** Harden production configuration: require secure JWT secret, externalize CORS, disable Hibernate `ddl-auto=update` in production, and introduce database migrations.

### P1 — MVP reliability

- [ ] **PM-P1-01** Expand mobile offline model and sync queue for orders, customers, debts, and debt payments with idempotency protection.
- [ ] **PM-P1-02** Add mobile role-based navigation and action visibility for Admin, Accountant, and Sales.
- [ ] **PM-P1-03** Standardize backend/mobile ID contract for product, customer, debt, and order routes.
- [ ] **PM-P1-04** Add automated E2E/integration coverage for stock-in → sale → debt payment → cashbook → payroll.
- [ ] **PM-P1-05** Validate dashboard/report/export totals against source transactions, including cancelled and returned orders.

### P2 — Release polish

- [ ] **PM-P2-01** Resolve all Flutter analyzer lint/info findings targeted by project standards.
- [ ] **PM-P2-02** Add product and reliability analytics events for activation, POS success/failure, sync success/failure, and payroll calculation.
- [ ] **PM-P2-03** Document or remove unused infrastructure dependencies from local compose defaults.

---

## Summary Counts

| Phase | Backend Tasks | Mobile Tasks | Total |
|---|---|---|---|
| Phase 0 — Bugs | 3 | 9 | 12 |
| Week 2 — DB + Entities | 10 | 0 | 10 |
| Week 3 — Inventory + Import | 5 | 2 | 7 |
| Week 4 — Sales / POS | 4 | 6 | 10 |
| Week 5 — Customer + Debt | 5 | 7 | 12 |
| Week 6 — Accounting + Payroll | 4 | 5 | 9 |
| Week 7 — Dashboard + Reports | 6 | 6 | 12 |
| Week 8 — Security + Deploy | 9 | 0 | 9 |
| PM Review Addendum | 8 | 5 | 13 |
| **Total** | **54** | **40** | **94** |
