# CLAUDE.md — InvenAudit

## Project Overview

**InvenAudit** — full business management system for Vietnamese SMEs: POS sales, inventory, customer debt, accounting, payroll, and dashboard. Spring Boot REST API backend + offline-first Flutter mobile app.

## Development Commands

### Backend (Spring Boot / Maven)
```bash
cd backend
mvn spring-boot:run                    # Run locally (Postgres on localhost:5432)
mvn test                               # Run tests
mvn verify                             # Run integration tests
mvn -B -DskipTests package             # Build JAR
```
Or from repo root: `.\run-local.ps1` (loads .env, sets SPRING_PROFILES_ACTIVE=local)

### Mobile (Flutter / Dart)
```bash
cd mobile
flutter pub get                        # Install dependencies
dart run build_runner build --delete-conflicting-outputs  # MUST run after modifying Drift tables, JSON models, or Riverpod providers
flutter run                            # Run app
flutter test                           # Tests
flutter analyze                        # Lint
```

### Docker (Full Stack)
```bash
docker compose up -d                   # Start all (Postgres, Redis, RabbitMQ, MongoDB, backend)
docker compose up -d --build           # Rebuild + start
docker compose down -v                 # Tear down + wipe data
```

## Architecture

### Backend — Spring Boot
Layered: **Controller → Service → Repository → Entity**. Package root: `com.invenaudit`

- `config/` — SecurityConfig (JWT, CORS, BCrypt 12, @PreAuthorize RBAC), DataSeeder, OpenApiConfig
- `controller/` — REST controllers (one per domain)
- `service/` — Business logic (StockTransactionService, AuditSessionService, ReportService, etc.)
- `entity/` — JPA entities; StockTransaction is @Audited (Hibernate Envers, `_audit` suffix)
- `security/` — JwtAuthFilter, JwtTokenProvider (access 15min / refresh 7d), UserPrincipal
- `dto/request/` and `dto/response/` — separate DTOs per endpoint
- `exception/` — GlobalExceptionHandler with custom exceptions

Spring Profiles: `local` (localhost Postgres), `docker` (service hostname), `prod`

### Mobile — Flutter
```
lib/
├── main.dart              # ProviderScope + MaterialApp.router
├── core/
│   ├── config/            # AppConstants (base URL, timeouts)
│   ├── network/           # DioClient (JWT interceptor, 401→refresh→retry)
│   ├── router/            # GoRouter: /login → ShellRoute with tabs
│   └── theme/             # Light + dark themes
├── data/
│   ├── local/             # Drift AppDatabase (SQLite); tables with syncStatus
│   ├── models/            # JSON-serializable models (json_serializable)
│   ├── remote/            # ApiService (all Dio HTTP calls)
│   └── repository/        # Repository pattern (local DB or remote API)
└── features/              # auth, products, inventory, stock_in, stock_out, scanner, audit, reports, sync
```
State: Riverpod (primary) + flutter_bloc (legacy). Use Riverpod for new code.
Offline-first: SyncManager on 30s timer + connectivity events, LocalSyncQueue table.
Code gen: Drift tables, JSON models, Riverpod providers all need `build_runner`.

## Roles & Permissions (v2)

3 roles: **Admin** (all access), **Sales** (invoices, own data, customers), **Accountant** (inventory, accounting, payroll, reports).

| Feature | Admin | Sales | Accountant |
|---------|:-----:|:-----:|:----------:|
| Product CRUD | ✔ create/edit/delete | ✔ view/scan | ✔ create/edit |
| Stock in/adjustment/audit | ✔ | | ✔ |
| View inventory | ✔ | ✔ | ✔ |
| Create invoice (POS) | ✔ | ✔ | |
| View invoices | ✔ all | ✔ own only | ✔ all |
| Cancel invoice | ✔ | | |
| Apply discount / returns | ✔ | ✔ | |
| Customer CRUD | ✔ | ✔ create/edit | ✔ edit |
| Debt payment | ✔ | ✔ | ✔ |
| Debt limit config | ✔ | | ✔ |
| Record income/expense | ✔ | | ✔ |
| Cash book / financial report | ✔ | | ✔ |
| Salary config | ✔ | | |
| Commission config | ✔ | | ✔ |
| Calculate/view payroll | ✔ | ✔ own only | ✔ |
| Dashboard/reports | ✔ | ✔ own data | ✔ |
| User management | ✔ | | |
| Audit log | ✔ | | ✔ |
| Import/Export Excel | ✔ | | ✔ |

## Business Rules (Must Enforce)

**Product:** Unique code (barcode/internal). No delete if transactions exist. Admin sets prices manually. 3 price tiers: retail/wholesale/bulk. Excel import supported.

**Inventory:** Only Admin+Accountant do stock-in. Stock-in receipts immutable after creation (errors → create adjustment). Real-time inventory. Block stock-out if insufficient. Adjustments require reason.

**Sales:** Staff create invoices only (no edit/delete ever). Inventory deducted immediately on invoice creation. Supports discount (% or amount), price tier selection, POS barcode scan, returns (create return receipt → restore inventory).

**Customer:** Unique phone number. Each customer has debt credit limit. Purchase history tracked.

**Debt:** Auto-generated when unpaid. Block sales if exceeding limit. Alert at ~80% of limit. Payment history with notes.

**Payroll:** Salary = base + commission. Commission = % of revenue from PAID orders only. No commission cap. No salary advance. Revenue attributed to order creator.

**System:** Only Admin creates users. Role-based auth. All create/update/delete operations logged. Logs immutable (no edit/delete). Dashboard real-time. Sales sees only own data in reports.

## API Endpoints (v2 Target)

| Method | Path | Auth |
|--------|------|------|
| POST | /auth/login, /auth/refresh | All |
| CRUD | /users | Admin |
| CRUD | /products | Admin, Accountant (delete: Admin only) |
| POST | /products/import | Admin, Accountant |
| GET | /products/barcode | All |
| GET/POST | /products/{id}/prices | All / Admin |
| POST | /stock-in, /stock-adjust, /stock-audit | Admin, Accountant |
| GET | /inventory | All |
| POST | /orders | Admin, Sales |
| GET | /orders, /orders/{id} | All (Sales: own only) |
| DELETE | /orders/{id} | Admin |
| POST | /orders/{id}/returns | Admin, Sales |
| CRUD | /customers | Admin, Sales, Accountant |
| GET | /customers/{id}/orders, /customers/{id}/debt | All |
| POST | /debt/payment | Admin, Sales, Accountant |
| GET | /debt | All |
| POST | /accounting/receipts | Admin, Accountant |
| POST | /accounting/payments | Accountant |
| GET | /accounting/cashbook | Accountant |
| GET | /reports/finance, /reports/sales | Accountant / All |
| POST | /salary/config | Admin |
| POST | /commission/config | Admin, Accountant |
| POST | /payroll/calc | Accountant |
| GET | /payroll | All (Sales: own only) |
| GET | /dashboard | All |
| GET | /logs | Admin, Accountant |

## Default Credentials (DataSeeder)

| Username | Password | Role |
|----------|----------|------|
| admin | admin123 | ADMIN |
| accountant | acc123 | ACCOUNTANT |
| warehouse | wh123 | WAREHOUSE |
| auditor | audit123 | AUDITOR |

## Key Documentation

- `documentation/v2/dev/design.md` — Full technical design: DB schema (all CREATE TABLE DDL), backend services, mobile screens, business rule enforcement points
- `documentation/v2/dev/task.md` — Complete task list with 81 tasks across 8 weeks
- `documentation/v2/dev/plan.md` — Development plan with milestones
- `documentation/v2/files/` — Original .docx and .xlsx business documents
- `documentation/v2/Image_kiotviet/` — KiotViet reference screenshots

## Implementation Status

**v1 Complete:** Auth/JWT, user management, tenant/warehouse, categories, suppliers, product catalog, stock in/out, inventory view, barcode scanner, local Drift DB, Swagger UI

**v2 In Progress:** See `documentation/v2/dev/task.md` for full status. Major modules to build: Sales/POS, Customer, Debt, Accounting, Payroll, Dashboard, Reports, Excel import/export.
