# plan.md — InvenAudit v2 Development Plan

> Generated: 2026-04-15. Timeline follows the 8-week masterplan from Tài liệu nghiệp vụ.xlsx.

---

## Overview

v2 expands InvenAudit from a warehouse audit tool into a full business management system for Vietnamese SMEs. The existing codebase covers the inventory/audit foundation (Phase 1). v2 adds six new modules: **Sales (POS)**, **Customer Management**, **Debt/Accounts Receivable**, **Accounting**, **Payroll**, and a **Dashboard**.

The 8-week plan below maps v2 requirements to concrete backend + mobile milestones.

---

## Phase 0 — Bug Fixes & Foundation (Pre-work, ~3 days)

Must be done before adding v2 features. The existing code has broken screens and logic.

**Backend fixes:**
- `StockTransactionService.getStock()` — fix null warehouseId query (uses wrong repo method)
- Add `SALES` role to `DataSeeder.java`
- Add `SALE_OUT` and `RETURN_IN` to `stock_txn_type` enum in PostgreSQL + Java enum

**Mobile fixes:**
- `StockInFormScreen` / `StockOutFormScreen` — wire Save button to `ApiService` (or `LocalSyncQueue`)
- `StockInListScreen` / `StockOutListScreen` — implement real transaction list fetch
- `SyncManager._parsePayload()` — implement actual payload serialization for `stock_transaction`
- `ProductFormScreen` — pre-populate fields in edit mode
- `AppConstants.baseUrl` — detect Android emulator and use `10.0.2.2:8080`
- `AuditFormScreen` — replace raw integer warehouse input with warehouse dropdown

---

## Week 1 — System Understanding & Database Design

**Goal:** Finalize ERD for all v2 tables. No code yet.

**Tasks:**
- Review all v2 documents and confirm scope with stakeholders
- Finalize ERD: add `product_prices`, `customers`, `debt_records`, `debt_payments`, `orders`, `order_items`, `order_returns`, `order_return_items`, `cash_transactions`, `salary_configs`, `commission_configs`, `payroll_records`
- Confirm role changes: ADMIN / SALES / ACCOUNTANT (deprecate WAREHOUSE, AUDITOR)
- Write all DDL SQL (see `design.md` Section 3 for full DDL)

**Output:** Final ERD, confirmed DB schema, DDL scripts ready to apply

---

## Week 2 — Database Migration + Backend Core

**Goal:** All new tables exist in DB; Spring entities and repos scaffolded.

**Tasks:**
- Apply DDL for all 12 new tables (run against local Postgres)
- Add new ENUMs: `PriceTier`, `OrderStatus`, `PaymentStatus`, `CashTxnType`
- Alter `stock_txn_type` enum to add `SALE_OUT`, `RETURN_IN`
- Create JPA entities: `Customer`, `DebtRecord`, `DebtPayment`, `Order`, `OrderItem`, `OrderReturn`, `OrderReturnItem`, `CashTransaction`, `SalaryConfig`, `CommissionConfig`, `PayrollRecord`, `ProductPrice`
- Create Spring Data repositories for all new entities
- Update `DataSeeder.java` to seed `SALES` role and sample customer + product prices
- Create request/response DTOs for Customer and Product Price APIs
- Implement `CustomerController` + `CustomerService` (CRUD, unique phone check)
- Implement `ProductPriceController` + `ProductPriceService` (set/get price tiers per product)
- Fix Phase 0 backend bug: `getStock()` null warehouseId

**Output:** DB migrated, customer API and product price tier API functional in Swagger

---

## Week 3 — Inventory API Hardening + Product Import

**Goal:** Complete the inventory module to v2 spec before adding Sales flow.

**Tasks:**
- `StockTransactionService`: make STOCK_IN auto-approve on creation (remove draft path — v2 rule IN-02: immutable once created)
- `StockTransactionService`: enforce IN-05 (block stock-out if insufficient quantity)
- Add `reason` field support for ADJUSTMENT transactions (rule IN-07)
- Implement `POST /api/v1/products/import` — parse multipart .xlsx via Apache POI, validate, bulk-create products with RETAIL price tier
- Implement `GET /api/v1/logs` — paginated audit log viewer (Admin, Accountant)
- Mobile: fix all Phase 0 mobile bugs (see Phase 0 list above)
- Mobile: bump Drift DB to schema version 2, add migration for new local tables structure

**Output:** Inventory module complete to v2 spec; product Excel import working

---

## Week 4 — Sales (POS) Module

**Goal:** Core sales flow functional end-to-end (create invoice → deduct stock → record debt).

**Backend tasks:**
- Implement `OrderService.createOrder()`:
  - Accept `customer_id` (optional — walk-in sale), `order_items[]`, `discount_amount`, `paid_amount`
  - Resolve `unit_price` from `product_prices` by `price_tier` selected
  - Check `customer.debt_limit`: if `current_debt + (total - paid) > debt_limit` → reject (rule DE-02)
  - Deduct inventory: create `SALE_OUT` stock_transaction + transaction_lines atomically
  - If `paid_amount < total_amount`: create/update `debt_records` and `debt_payments`
  - Write `cash_transactions` RECEIPT entry for `paid_amount`
  - Write `audit_log` entry
- Implement `OrderController`: `POST /orders`, `GET /orders` (with role filter: Sales sees own), `GET /orders/{id}`, `DELETE /orders/{id}` (Admin only — cancel, restore inventory)
- Implement `OrderReturnService` + `POST /orders/{id}/returns`: restore inventory (RETURN_IN), reduce debt if order was unpaid, update audit log

**Mobile tasks:**
- Create `POSScreen`: barcode-scan or search to add items, select price tier (lẻ/sỉ/sỉ lớn), input discount, select customer (optional), choose pay-now vs. credit
- Create `OrderListScreen` + `OrderDetailScreen`
- Wire `POSScreen` "Confirm" to `ApiService.createOrder()` + fallback `LocalSyncQueue`
- Add `local_orders` and `local_order_items` Drift tables (schema v3)

**Output:** Sales person can create a POS invoice on mobile; inventory deducted; debt recorded

---

## Week 5 — Customer Management + Debt Module

**Goal:** Customers can be managed; debt lifecycle complete.

**Backend tasks:**
- `CustomerController` already scaffolded in Week 2 — complete `GET /customers/{id}/orders` (order history) and `GET /customers/{id}/debt`
- Implement `DebtService.recordPayment()`:
  - Validate `amount <= debt_records.total_debt`
  - Create `debt_payments` record (with note)
  - Decrement `debt_records.total_debt`
  - Write `cash_transactions` RECEIPT
  - Write `audit_log`
- Implement `DebtController`: `POST /debt/payment`, `GET /debt` (paginated list), `GET /debt/{customerId}`
- Debt warning: return `debtWarningPercent` in `GET /customers/{id}` when `total_debt / debt_limit > 0.8`

**Mobile tasks:**
- `CustomerListScreen` + `CustomerFormScreen` (create/edit)
- `CustomerDetailScreen` — shows purchase history + current debt
- `DebtListScreen` — all customers with outstanding balance
- `DebtPaymentScreen` — select customer, enter amount + note, confirm
- Add `local_customers` and `local_debts` Drift tables (schema v4)

**Output:** Full customer and debt lifecycle working on mobile

---

## Week 6 — Accounting + Payroll

**Goal:** Cash cashbook and salary calculation functional.

**Backend tasks:**
- Implement `AccountingService`: create receipt/payment, cashbook query (grouped by date, running balance), financial summary (total receipt, total payment, net)
- Implement `AccountingController`: `POST /accounting/receipts`, `POST /accounting/payments`, `GET /accounting/cashbook`, `GET /reports/finance`
- Implement `PayrollService.calculatePayroll()`:
  - Input: `userId`, `periodStart`, `periodEnd`
  - Sum `orders.total_amount` where `created_by = userId` AND `payment_status IN ('PAID', 'PARTIAL')` AND `order_date` in period (rule PA-03: commission only on paid revenue)
  - `commission_amount = total_paid_revenue × commission_rate`
  - `total_salary = base_salary + commission_amount`
  - Save to `payroll_records` (confirmed_by = null until Accountant confirms)
- Implement `PayrollController`: `POST /payroll/salary-config`, `POST /payroll/commission-config`, `POST /payroll/calculate`, `GET /payroll` (Sales sees own row only)

**Mobile tasks:**
- `CashbookScreen` + `CashTransactionFormScreen`
- `PayrollScreen` (list all employees — Accountant; own row — Sales)
- `PayrollConfigScreen` (Admin/Accountant sets base salary + commission rate per user)
- Wire Accountant "Calculate payroll" action → `ApiService.calculatePayroll()`

**Output:** Accounting cashbook and payroll calculation functional

---

## Week 7 — Dashboard + Reports + Excel Export

**Goal:** Dashboard with real-time data; all reports complete; Excel export for all report types.

**Backend tasks:**
- Implement `DashboardService.getSummary()`:
  - Today's revenue (sum of today's orders `total_amount`)
  - Total outstanding debt (sum `debt_records.total_debt`)
  - Low-stock count (products below `min_stock_qty`)
  - Sales count today
  - Top 5 products by revenue this month
- Implement `GET /api/v1/dashboard`
- Implement `GET /reports/sales` — revenue by user, by period
- Implement `GET /reports/transactions/export` — Excel export for transaction report
- Implement `GET /reports/sales/export` — Excel export for sales report
- Implement `GET /audit-sessions/{id}/export` — audit session Excel report

**Mobile tasks:**
- `DashboardScreen` using `fl_chart`: bar chart (daily revenue 7 days), pie chart (inventory by category)
- Make Dashboard the default tab (index 0)
- `SalesReportScreen` — revenue by employee, date range picker
- Wire all "Export Excel" buttons to call backend export endpoints + `open_file` to show downloaded file
- `AuditLogScreen` — paginated list of audit_log entries

**Output:** Dashboard live; all reports + Excel exports functional

---

## Week 8 — Polish, Testing & Deploy

**Goal:** System stable, bug-free, deployable.

**Tasks:**
- End-to-end testing: full sales flow, stock-in → order → return → payroll cycle
- Fix all bugs found in integration testing
- SQLCipher: encrypt local SQLite (replace Drift native driver with sqflite_sqlcipher)
- `flutter analyze` — resolve all warnings
- Performance: ensure API responses < 500ms; add DB indexes from `design.md` Section 3
- Docker: update `docker-compose.yml` — ensure `application-docker.properties` has all new env vars
- CI/CD: GitHub Actions pipeline for `mvn test` + `flutter test`
- Deploy to VPS / Railway
- Smoke test with real Android device

**Output:** v2 system live and running

---

## What's Out of Scope for v2

Per BRD v2 (Section 3.2 "Ngoài phạm vi"):
- Misa/Fast integration
- Manufacturing / BOM modules
- Full HRM (beyond basic payroll)
- Firebase Push Notifications (deferred to v3)
- AI inventory forecasting (deferred to v3 — Anthropic SDK in package.json)
