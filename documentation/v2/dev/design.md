# design.md — InvenAudit v2 Technical Design

> Generated: 2026-04-15. Based on BRD_InvenAudit_v2, SRS_InvenAudit_v2, DB_Design_InvenAudit_v2, and Tài liệu nghiệp vụ.xlsx.

---

## 1. Scope Shift: v1 → v2

v1 was an **inventory audit tool** (warehouse stock-take, approval workflows, adjustment transactions).
v2 is a **full business management system**: POS sales, customer debt, accounting cashbook, payroll, and dashboard — with inventory as a sub-module.

The two systems share the same backend, DB, and mobile app. v2 extends rather than replaces v1, but several areas need structural changes.

---

## 2. Role Changes

| v1 Role | v2 Role | Change |
|---|---|---|
| ADMIN | ADMIN | Unchanged — all access |
| ACCOUNTANT | ACCOUNTANT | Expanded: now owns accounting, payroll, financial reports |
| WAREHOUSE | (removed as separate role) | Responsibilities fold into ACCOUNTANT |
| AUDITOR | (removed as separate role) | Responsibilities fold into ACCOUNTANT / ADMIN |
| *(new)* | SALES | New role — create invoices, view own orders/commissions, create customers |

**Action required:** Add `SALES` role to `roles` table seed in `DataSeeder.java`. Existing v1 roles (WAREHOUSE, AUDITOR) can remain for backwards compat or be migrated.

---

## 3. Database Schema Changes

### 3.1 Tables to ADD (new in v2)

#### `product_prices` — Multi-tier pricing
```sql
CREATE TYPE price_tier AS ENUM ('RETAIL', 'WHOLESALE', 'BULK');
CREATE TABLE product_prices (
  id          BIGSERIAL PRIMARY KEY,
  product_id  BIGINT NOT NULL REFERENCES products(id),
  tier        price_tier NOT NULL,
  price       NUMERIC(15,2) NOT NULL,
  cost_price  NUMERIC(15,2),
  updated_at  TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_by  BIGINT REFERENCES users(id),
  UNIQUE (product_id, tier)
);
```
*Note: replaces the single `sale_price` column on `products`. Keep `sale_price` as a fallback default (RETAIL tier).*

#### `customers` — Customer master
```sql
CREATE TABLE customers (
  id          BIGSERIAL PRIMARY KEY,
  external_id UUID NOT NULL DEFAULT gen_random_uuid() UNIQUE,
  tenant_id   BIGINT NOT NULL REFERENCES tenants(id),
  name        VARCHAR(255) NOT NULL,
  phone       VARCHAR(20),
  email       VARCHAR(255),
  address     TEXT,
  debt_limit  NUMERIC(15,2) NOT NULL DEFAULT 0,
  is_active   BOOLEAN NOT NULL DEFAULT TRUE,
  is_deleted  BOOLEAN NOT NULL DEFAULT FALSE,
  created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
  UNIQUE (tenant_id, phone)
);
```

#### `debt_records` — Running balance per customer
```sql
CREATE TABLE debt_records (
  id          BIGSERIAL PRIMARY KEY,
  customer_id BIGINT NOT NULL REFERENCES customers(id) UNIQUE,
  tenant_id   BIGINT NOT NULL REFERENCES tenants(id),
  total_debt  NUMERIC(15,2) NOT NULL DEFAULT 0,
  updated_at  TIMESTAMP NOT NULL DEFAULT NOW()
);
```

#### `debt_payments` — Payment history
```sql
CREATE TABLE debt_payments (
  id          BIGSERIAL PRIMARY KEY,
  customer_id BIGINT NOT NULL REFERENCES customers(id),
  order_id    BIGINT REFERENCES orders(id),
  amount      NUMERIC(15,2) NOT NULL,
  note        TEXT,
  paid_at     TIMESTAMP NOT NULL DEFAULT NOW(),
  created_by  BIGINT NOT NULL REFERENCES users(id)
);
```

#### `orders` — Sales invoices
```sql
CREATE TYPE order_status   AS ENUM ('COMPLETED', 'CANCELLED', 'RETURNED');
CREATE TYPE payment_status AS ENUM ('PAID', 'PARTIAL', 'UNPAID');

CREATE TABLE orders (
  id              BIGSERIAL PRIMARY KEY,
  external_id     UUID NOT NULL DEFAULT gen_random_uuid() UNIQUE,
  tenant_id       BIGINT NOT NULL REFERENCES tenants(id),
  customer_id     BIGINT REFERENCES customers(id),
  order_date      TIMESTAMP NOT NULL DEFAULT NOW(),
  status          order_status NOT NULL DEFAULT 'COMPLETED',
  payment_status  payment_status NOT NULL DEFAULT 'UNPAID',
  subtotal        NUMERIC(15,2) NOT NULL,
  discount_amount NUMERIC(15,2) NOT NULL DEFAULT 0,
  total_amount    NUMERIC(15,2) NOT NULL,
  paid_amount     NUMERIC(15,2) NOT NULL DEFAULT 0,
  debt_amount     NUMERIC(15,2) GENERATED ALWAYS AS (total_amount - paid_amount) STORED,
  note            TEXT,
  created_by      BIGINT NOT NULL REFERENCES users(id),
  cancelled_by    BIGINT REFERENCES users(id),
  cancelled_at    TIMESTAMP
);
CREATE INDEX idx_orders_tenant_date   ON orders(tenant_id, order_date);
CREATE INDEX idx_orders_customer      ON orders(customer_id, order_date);
CREATE INDEX idx_orders_created_by    ON orders(created_by, order_date);
```

#### `order_items` — Invoice line items
```sql
CREATE TABLE order_items (
  id          BIGSERIAL PRIMARY KEY,
  order_id    BIGINT NOT NULL REFERENCES orders(id),
  product_id  BIGINT NOT NULL REFERENCES products(id),
  price_tier  price_tier NOT NULL,
  unit_price  NUMERIC(15,2) NOT NULL,
  quantity    NUMERIC(15,3) NOT NULL,
  discount    NUMERIC(15,2) NOT NULL DEFAULT 0,
  total       NUMERIC(15,2) NOT NULL
);
```

#### `order_returns` + `order_return_items` — Return receipts
```sql
CREATE TABLE order_returns (
  id           BIGSERIAL PRIMARY KEY,
  order_id     BIGINT NOT NULL REFERENCES orders(id),
  return_date  TIMESTAMP NOT NULL DEFAULT NOW(),
  total_refund NUMERIC(15,2) NOT NULL,
  created_by   BIGINT NOT NULL REFERENCES users(id)
);
CREATE TABLE order_return_items (
  id          BIGSERIAL PRIMARY KEY,
  return_id   BIGINT NOT NULL REFERENCES order_returns(id),
  product_id  BIGINT NOT NULL REFERENCES products(id),
  quantity    NUMERIC(15,3) NOT NULL,
  unit_price  NUMERIC(15,2) NOT NULL
);
```

#### `cash_transactions` — Accounting cashbook
```sql
CREATE TYPE cash_txn_type AS ENUM ('RECEIPT', 'PAYMENT');
CREATE TABLE cash_transactions (
  id               BIGSERIAL PRIMARY KEY,
  tenant_id        BIGINT NOT NULL REFERENCES tenants(id),
  transaction_type cash_txn_type NOT NULL,
  amount           NUMERIC(15,2) NOT NULL,
  description      TEXT,
  reference_id     BIGINT,
  reference_type   VARCHAR(50),
  transaction_date DATE NOT NULL DEFAULT CURRENT_DATE,
  created_by       BIGINT NOT NULL REFERENCES users(id),
  created_at       TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_cash_tenant_date ON cash_transactions(tenant_id, transaction_date);
```

#### `salary_configs` — Base salary per employee
```sql
CREATE TABLE salary_configs (
  id          BIGSERIAL PRIMARY KEY,
  user_id     BIGINT NOT NULL REFERENCES users(id) UNIQUE,
  tenant_id   BIGINT NOT NULL REFERENCES tenants(id),
  base_salary NUMERIC(15,2) NOT NULL DEFAULT 0,
  updated_at  TIMESTAMP NOT NULL DEFAULT NOW()
);
```

#### `commission_configs` — Commission rate per employee
```sql
CREATE TABLE commission_configs (
  id              BIGSERIAL PRIMARY KEY,
  user_id         BIGINT NOT NULL REFERENCES users(id) UNIQUE,
  tenant_id       BIGINT NOT NULL REFERENCES tenants(id),
  commission_rate NUMERIC(5,4) NOT NULL DEFAULT 0,  -- e.g. 0.0250 = 2.5%
  updated_at      TIMESTAMP NOT NULL DEFAULT NOW()
);
```

#### `payroll_records` — Payroll per period per employee
```sql
CREATE TABLE payroll_records (
  id               BIGSERIAL PRIMARY KEY,
  tenant_id        BIGINT NOT NULL REFERENCES tenants(id),
  user_id          BIGINT NOT NULL REFERENCES users(id),
  period_start     DATE NOT NULL,
  period_end       DATE NOT NULL,
  base_salary      NUMERIC(15,2) NOT NULL,
  total_revenue    NUMERIC(15,2) NOT NULL,
  commission_rate  NUMERIC(5,4) NOT NULL,
  commission_amount NUMERIC(15,2) NOT NULL,
  total_salary     NUMERIC(15,2) NOT NULL,
  confirmed_by     BIGINT REFERENCES users(id),
  confirmed_at     TIMESTAMP,
  created_at       TIMESTAMP NOT NULL DEFAULT NOW()
);
```

### 3.2 Tables to MODIFY (existing in v1)

#### `stock_transactions` — Add new enum values
```sql
-- Add to stock_txn_type enum:
ALTER TYPE stock_txn_type ADD VALUE 'SALE_OUT';   -- auto-created on order confirmation
ALTER TYPE stock_txn_type ADD VALUE 'RETURN_IN';  -- auto-created on order return
```

#### `products` — Price tier migration
- Keep existing `cost_price` and `sale_price` columns (backwards compat)
- Seed a `product_prices` row (RETAIL tier) for each existing product from `sale_price`
- Mark `sale_price` as deprecated in code (do not remove yet)

### 3.3 Tables that STAY as-is
`tenants`, `users`, `roles`, `user_roles`, `refresh_tokens`, `warehouses`, `warehouse_locations`, `categories`, `suppliers`, `inventory_items`, `transaction_lines`, `audit_sessions`, `audit_lines`, `audit_log` — all unchanged.

---

## 4. Backend Architecture Changes

### 4.1 New Entities (Java)
One JPA entity per new table:
`Customer`, `DebtRecord`, `DebtPayment`, `Order`, `OrderItem`, `OrderReturn`, `OrderReturnItem`, `CashTransaction`, `SalaryConfig`, `CommissionConfig`, `PayrollRecord`, `ProductPrice`

New enums: `PriceTier` (RETAIL/WHOLESALE/BULK), `OrderStatus`, `PaymentStatus`, `CashTxnType`

### 4.2 New Services
| Service | Key responsibility |
|---|---|
| `CustomerService` | CRUD customers; enforce unique phone per tenant |
| `OrderService` | Create order → validate debt limit → update inventory (SALE_OUT) → update debt_records → record cash if paid |
| `OrderReturnService` | Create return → restore inventory (RETURN_IN) → reduce debt if applicable |
| `DebtService` | Record debt payment → update debt_records → create debt_payments log |
| `AccountingService` | CRUD cash_transactions; cashbook query |
| `PayrollService` | Calculate payroll: sum paid orders by user in period × commission_rate + base_salary |
| `DashboardService` | Aggregate: today revenue, total debt, low-stock count, pending orders |
| `ProductPriceService` | CRUD product_prices; used by OrderService to resolve unit_price |
| `ExcelImportService` | Parse uploaded .xlsx, create products in bulk |

### 4.3 New Controllers & Endpoints

| Method | Path | Role | Description |
|---|---|---|---|
| GET/POST/PUT/DELETE | `/api/v1/customers` | Admin, Sales, Accountant | Customer CRUD |
| GET | `/api/v1/customers/{id}/orders` | All | Customer order history |
| GET | `/api/v1/customers/{id}/debt` | All | Customer debt balance |
| POST | `/api/v1/orders` | Admin, Sales | Create order (POS) |
| GET | `/api/v1/orders` | All | List orders (Sales sees own only) |
| GET | `/api/v1/orders/{id}` | All | Order detail |
| DELETE | `/api/v1/orders/{id}` | Admin | Cancel order |
| POST | `/api/v1/orders/{id}/returns` | Admin, Sales | Create return |
| POST | `/api/v1/debt/payment` | Admin, Sales, Accountant | Record debt payment |
| GET | `/api/v1/debt` | All | List customer debts |
| POST | `/api/v1/accounting/receipts` | Admin, Accountant | Record cash receipt |
| POST | `/api/v1/accounting/payments` | Accountant | Record cash payment |
| GET | `/api/v1/accounting/cashbook` | Accountant | Cashbook |
| GET | `/api/v1/reports/finance` | Accountant | Financial report |
| GET | `/api/v1/reports/sales` | All | Sales report by user/period |
| POST | `/api/v1/payroll/salary-config` | Admin | Set base salary |
| POST | `/api/v1/payroll/commission-config` | Admin, Accountant | Set commission rate |
| POST | `/api/v1/payroll/calculate` | Accountant | Calculate payroll for period |
| GET | `/api/v1/payroll` | All | View payroll (Sales sees own only) |
| GET | `/api/v1/dashboard` | All | Dashboard summary |
| POST | `/api/v1/products/import` | Admin, Accountant | Excel product import |
| GET | `/api/v1/products/{id}/prices` | All | Product price tiers |
| POST | `/api/v1/products/{id}/prices` | Admin | Set price tier |
| GET | `/api/v1/logs` | Admin, Accountant | View audit log |

### 4.4 Business Rules (backend enforcement)

| Rule | Where to enforce |
|---|---|
| PR-02: Cannot delete product if it has transactions | `ProductService.deleteProduct()` — check all transaction types incl. orders |
| PR-04: 3 price tiers | `ProductPriceService` + `product_prices` table |
| IN-02: Stock-in receipt immutable after creation | `StockTransactionService` — remove DRAFT status path for STOCK_IN; auto-approve on create |
| IN-05: Block stock-out if insufficient | `StockTransactionService.createStockOut()` — already partially done |
| SA-02: Cannot edit/delete order | `OrderService` — no update endpoint; only cancel (Admin) |
| SA-05: Deduct inventory immediately on order confirm | `OrderService.createOrder()` — create SALE_OUT stock_transaction immediately |
| SA-06: Return restores inventory | `OrderReturnService` — create RETURN_IN stock_transaction |
| DE-02: Block sale if debt exceeds limit | `OrderService.createOrder()` — validate `debt_records.total_debt + order.total > customer.debt_limit` |
| DE-03: Warn on approaching limit | Return `debtWarning: true` in order response when debt > 80% of limit |
| PA-03: Commission only on paid revenue | `PayrollService.calculatePayroll()` — sum only orders where payment_status = 'PAID' |
| LOG-01: Immutable audit log | Never add UPDATE/DELETE to `AuditLogRepository`; add `@PreAuthorize` block on admin delete |

---

## 5. Mobile Architecture Changes

### 5.1 New Local Drift Tables

```dart
// Add to AppDatabase (@DriftDatabase annotation)
class LocalOrders extends Table { ... }         // draft orders offline
class LocalOrderItems extends Table { ... }     // line items
class LocalCustomers extends Table { ... }      // customer cache
class LocalDebts extends Table { ... }          // debt balance cache
class LocalProducts updated to include priceTiers field (JSON encoded)
```

Schema version: bump from `1` → `2`. Write a `MigrationStrategy` in `AppDatabase`.

### 5.2 New Screens

| Screen | Route | Role |
|---|---|---|
| `POSScreen` (main sales entry) | `/pos` | Admin, Sales |
| `OrderListScreen` | `/orders` | All |
| `OrderDetailScreen` | `/orders/:id` | All |
| `OrderReturnScreen` | `/orders/:id/return` | Admin, Sales |
| `CustomerListScreen` | `/customers` | All |
| `CustomerFormScreen` | `/customers/new`, `/customers/:id` | Admin, Sales, Accountant |
| `CustomerDetailScreen` | `/customers/:id/detail` | All |
| `DebtListScreen` | `/debt` | All |
| `DebtPaymentScreen` | `/debt/:customerId/pay` | Admin, Sales, Accountant |
| `CashbookScreen` | `/accounting/cashbook` | Accountant |
| `CashTransactionFormScreen` | `/accounting/new` | Admin, Accountant |
| `PayrollScreen` | `/payroll` | All (Sales sees own) |
| `PayrollConfigScreen` | `/payroll/config` | Admin, Accountant |
| `DashboardScreen` | `/dashboard` | All (replace `/inventory` as default tab) |
| `AuditLogScreen` | `/logs` | Admin, Accountant |
| `UserManagementScreen` | `/users` | Admin |

### 5.3 Navigation Restructure

Current bottom nav has 7 tabs centred on inventory. v2 restructures it:

| Tab | Icon | Route | Who sees it |
|---|---|---|---|
| Dashboard | home | `/dashboard` | All |
| POS / Sales | point_of_sale | `/pos` | Admin, Sales |
| Inventory | inventory | `/inventory` | Admin, Accountant |
| Customers | people | `/customers` | All |
| Debt | account_balance | `/debt` | All |
| Reports | bar_chart | `/reports` | All |
| More | menu | `/more` (drawer) | All |

The "More" tab opens a drawer with: Accounting, Payroll, Products, Audit, System settings.

### 5.4 Sync Engine Changes

`SyncManager` needs handlers for the new entity types:
- `order` → POST `/api/v1/orders`
- `order_return` → POST `/api/v1/orders/{id}/returns`
- `debt_payment` → POST `/api/v1/debt/payment`
- `cash_transaction` → POST `/api/v1/accounting/receipts` or `/payments`

Fix the existing `_parsePayload()` stub — it currently returns `{}` for all entities.

### 5.5 Security: SQLCipher
SRS v2 requires local SQLite to be encrypted with SQLCipher.
Replace `drift/native.dart` with `drift_sqflite` + `sqflite_sqlcipher` plugin.
Store the encryption key in `flutter_secure_storage`.

---

## 6. Critical Bugs to Fix Before Building v2 Features

These are broken in the current codebase and must be resolved first:

1. **`StockInFormScreen` Save button** — no API call made. Must call `ApiService.createStockIn()` or write to `LocalSyncQueue`.
2. **`StockOutFormScreen` Save button** — same issue. Completely non-functional.
3. **`StockInListScreen` / `StockOutListScreen`** — placeholder stubs. Must fetch and display transactions.
4. **`SyncManager._parsePayload()`** — returns `{}`. All offline sync silently sends empty payloads.
5. **`ProductFormScreen` edit mode** — fields not pre-populated when `productId != null`.
6. **`AppConstants.baseUrl` for Android emulator** — `localhost:8080` doesn't work on Android; needs `10.0.2.2:8080`.
7. **`StockTransactionService.getStock()` null warehouseId** — calls wrong repository method when `warehouseId` is null.
8. **`AuditFormScreen` warehouse ID** — raw integer text input; should be a dropdown backed by warehouse list.

---

## 7. Tech Stack Additions Required

| Addition | Purpose | How |
|---|---|---|
| `sqflite_sqlcipher` (Flutter) | Encrypt local SQLite (SRS NFR) | Replace `drift/native.dart` |
| `file_picker` or `image_picker` (Flutter) | Product image upload, Excel import | Add to pubspec.yaml |
| `open_file` or `path_provider` (Flutter) | Download/open Excel exports | Add to pubspec.yaml |
| Spring `spring-boot-starter-web` multipart | Excel file upload endpoint | Already included via web starter |
| Firebase Admin SDK (Java) | Push notifications (Phase 2) | Add to pom.xml when needed |
| `flutter_local_notifications` (Flutter) | Local alerts for low stock/debt | Add to pubspec.yaml when needed |
