# InvenAudit - Complete Usage Guide

## Quick Start

### Step 1: Start the Backend Services

**Windows (PowerShell):**
```powershell
.\run-demo.ps1
```

**macOS/Linux (Bash):**
```bash
chmod +x run-demo.sh
./run-demo.sh
```

Wait 2-3 minutes for the backend to start.

### Step 2: Run the Mobile App (in another terminal)

**Windows/macOS/Linux:**
```bash
cd mobile
flutter run -d web
```

The app will open at http://localhost:55432

**Available Backend Commands:**
```bash
./run-demo.ps1 up              # Start backend services
./run-demo.ps1 up -Build       # Rebuild images and start
./run-demo.ps1 logs            # View live logs
./run-demo.ps1 restart         # Restart backend services
./run-demo.ps1 down            # Stop backend services
./run-demo.ps1 clean           # Remove all data (WARNING: data loss)
```

---

## Access URLs

| Service | URL | Purpose |
|---------|-----|---------|
| **Mobile Web App** | http://localhost:55432 | InvenAudit Flutter web application |
| **Backend API** | http://localhost:8080/api/v1 | REST API endpoints |
| **API Documentation** | http://localhost:8080/swagger-ui.html | Interactive API docs |
| **RabbitMQ Console** | http://localhost:15672 | Message queue management |
| **PostgreSQL** | localhost:5432 | Database (user: invenaudit) |

---

## Demo Accounts

All accounts share the same default password. Change them in production!

### Admin Account
- **Username:** `admin`
- **Password:** `admin123`
- **Role:** ADMIN
- **Permissions:** Full system access, user management, system settings
- **Use Case:** System setup, configuration, advanced reporting

### Accountant Account
- **Username:** `accountant`
- **Password:** `acc123`
- **Role:** ACCOUNTANT
- **Permissions:** Financial reports, cash accounting, debt management
- **Use Case:** Financial reconciliation, cash management

### Warehouse Account
- **Username:** `warehouse`
- **Password:** `wh123`
- **Role:** WAREHOUSE
- **Permissions:** Stock transactions, inventory operations
- **Use Case:** Receiving, dispatching stock, barcode scanning

### Auditor Account
- **Username:** `auditor`
- **Password:** `audit123`
- **Role:** AUDITOR
- **Permissions:** Audit sessions, inventory counting, audit approvals
- **Use Case:** Physical inventory counts, discrepancy review

### Sales Account
- **Username:** `sales`
- **Password:** `sales123`
- **Role:** SALES
- **Permissions:** Order creation, customer management
- **Use Case:** Sales order management, customer debt tracking

---

## Features by Role

### Warehouse Operator (`warehouse`)

**Primary Features:**
1. **Stock In (Receiving)**
   - Receive goods from suppliers
   - Scan barcodes or add items manually
   - Assign to warehouse location
   - Track receiving reference numbers

2. **Stock Out (Dispatch)**
   - Dispatch inventory to customers/departments
   - Record receiver and notes
   - Generate dispatch tickets
   - Barcode scanning support

3. **Inventory View**
   - Real-time stock levels by warehouse
   - Location tracking
   - Low stock alerts
   - Stock usage trends

4. **Barcode Scanner**
   - Quick product lookup via barcode
   - Create new products on demand
   - Add to transactions efficiently

---

### Auditor (`auditor`)

**Primary Features:**
1. **Audit Sessions**
   - Create new inventory audit
   - Select warehouse to audit
   - Load all current inventory automatically

2. **Physical Counting**
   - Record counted quantities
   - Compare with system quantities
   - Flag discrepancies
   - Add audit notes

3. **Audit Workflow**
   - OPEN → IN_REVIEW → APPROVED
   - Submit for review when complete
   - Approve only as needed

4. **Audit Reports**
   - View discrepancies
   - Export audit history
   - Track discrepancy trends

---

### Accountant (`accountant`)

**Primary Features:**
1. **Financial Reporting**
   - Inventory valuation reports
   - Transaction history by period
   - Cost analysis by category

2. **Cash Accounting**
   - Cash income/expense tracking
   - Payment reconciliation
   - Cash flow reports

3. **Debt Management**
   - Customer debt tracking
   - Payment history
   - Debt aging reports

4. **Reports & Export**
   - Excel export capability
   - Multi-format reports
   - Historical data archival

---

### Sales (`sales`)

**Primary Features:**
1. **Order Management**
   - Create sales orders
   - Manage order items
   - Track order status (PENDING → APPROVED → COMPLETED)

2. **Customer Management**
   - Customer profiles
   - Debt tracking
   - Pricing tier assignment

3. **Pricing**
   - Multi-tier pricing (retail/wholesale/bulk)
   - Price history
   - Customer-specific pricing

---

### Admin (`admin`)

**Primary Features:**
1. **System Management**
   - User account management
   - Role assignment
   - Warehouse setup

2. **Product Catalog**
   - Product creation/editing
   - Category management
   - Supplier management

3. **Reporting**
   - System audit logs
   - Performance metrics
   - Data integrity checks

---

## Key Workflows

### Workflow 1: Receiving Stock (Warehouse Operator)

**Steps:**
1. Log in as `warehouse` user
2. Navigate to **Stock In** tab
3. Click **New Receipt** button
4. Fill in details:
   - Reference No. (optional)
   - Supplier info (optional)
   - Notes
5. Add items:
   - **Option A (Barcode):** Click scanner icon, scan barcode
   - **Option B (Manual):** Click add icon, enter product name, quantity, unit
6. Click **Save**
7. Item appears in Stock In list
8. Status: PENDING (awaiting approval)

**Expected Result:**
- Receipt is queued for sync (offline mode)
- On connection, sends to backend
- Inventory levels update
- Transaction appears in history

---

### Workflow 2: Physical Inventory Count (Auditor)

**Steps:**
1. Log in as `auditor` user
2. Navigate to **Audit** tab
3. Click **New Audit Session**
4. Fill in:
   - Session name (e.g., "Monthly Count - Main Warehouse")
   - Select warehouse
   - Optional notes
5. Click **Create**
   - System loads all inventory items from that warehouse
6. For each item, record counted quantity:
   - Tap item
   - Enter counted quantity
   - Save (quantity compared to system)
7. When done, click **Submit for Review**
8. Status changes to: IN_REVIEW
9. Admin/Auditor can then **Approve**
   - System creates ADJUSTMENT transactions for discrepancies
   - Inventory corrected to counted values

**Expected Result:**
- Discrepancies are recorded
- ADJUSTMENT transactions created automatically
- Inventory reflects physical count
- Audit trail maintained

---

### Workflow 3: Creating a Sales Order (Sales)

**Steps:**
1. Log in as `sales` user
2. Navigate to **Orders** section
3. Click **New Order**
4. Select customer (or create new)
5. Add items:
   - Select product
   - Enter quantity
   - Price auto-calculates based on tier
6. Set order notes/reference
7. Click **Save**
8. Order status: PENDING
9. Admin can approve (APPROVED → available for dispatch)

**Expected Result:**
- Order appears in dashboard
- Warehouse can see approved orders
- Inventory reserved (optional, depends on config)
- Sales rep can track status

---

### Workflow 4: Viewing Reports (Accountant)

**Steps:**
1. Log in as `accountant` user
2. Navigate to **Reports** section
3. Choose report type:
   - **Inventory Report** - stock levels, valuation
   - **Transaction Report** - in/out/adjustment history
   - **Low Stock Report** - items below minimum
4. Select date range (if applicable)
5. View on-screen
6. Click **Export to Excel** (if available)

**Expected Result:**
- Report displays with all data
- Charts and summaries visible
- Excel file downloads
- Data can be audited in spreadsheet

---

## Advanced Features

### Offline-First Sync

InvenAudit mobile works offline:
- All data cached locally
- Transactions queued when offline
- Automatic sync every 30 seconds when online
- Manual refresh available

**Sync Status:**
- Look for sync icon in header
- Green: synced ✓
- Orange: syncing...
- Red: sync error (will retry)

### Barcode Scanner

**Supported Actions:**
1. **Found Product** → Shows quantity dialog
2. **Unknown Barcode** → Offers quick product creation
3. **Multiple Scans** → Can add multiple items in sequence

**Tips:**
- Use device camera
- Good lighting recommended
- Barcode must be in system or create it

### Multi-Warehouse Operations

- Each transaction must have a warehouse
- Inventory per warehouse/location
- Reports can filter by warehouse
- Audit counts per warehouse

### Pricing Tiers

Products can have multiple prices:
- **Retail:** Customer at any volume
- **Wholesale:** 10+ units
- **Bulk:** 50+ units

Sales app applies tier automatically based on order quantity.

---

## Troubleshooting

### Application Won't Load (localhost:5000)

**Check:**
1. Docker containers running: `docker ps`
2. Backend logs: `./run-demo.ps1 logs` (search for "backend")
3. Restart: `./run-demo.ps1 restart`

**If Mobile Image Won't Build:**
- Ensure Flutter is installed
- Run: `./run-demo.ps1 down && ./run-demo.ps1 up -Build`

### Login Fails

**Check:**
1. Verify credentials (case-sensitive email)
2. Check backend logs for auth errors
3. Ensure database is ready (wait 30 seconds)

### Sync Not Working

**Check:**
1. Internet connection
2. Backend health: http://localhost:8080/swagger-ui.html
3. Restart mobile app
4. Check browser console (F12) for errors

### Database Connection Error

**Check:**
1. PostgreSQL container running: `docker ps | grep postgres`
2. Wait for DB to initialize (first run takes ~30s)
3. Check PostgreSQL logs: `docker logs invenaudit_postgres_1`

### Port Already in Use

**If port 5000, 8080, or 5432 are in use:**
```bash
# Find what's using the port
lsof -i :5000  # macOS/Linux
netstat -ano | findstr :5000  # Windows

# Kill the process or use different port in docker-compose.yml
```

---

## Demo Scenarios

### Scenario 1: End-to-End Inventory Flow (15 minutes)

1. **Create Products** (Admin)
   - Go to Products
   - Create 3 sample products with barcodes

2. **Receive Stock** (Warehouse)
   - Stock In → New Receipt
   - Add the 3 products with quantities
   - Save

3. **Count Inventory** (Auditor)
   - Audit → New Session
   - Record same quantities as received
   - Submit for review

4. **Approve & View** (Admin)
   - Approve audit
   - View Inventory report
   - Confirm quantities match

---

### Scenario 2: Sales Order with Pricing (10 minutes)

1. **Create Customer** (Admin)
   - Set up customer with tier pricing

2. **Create Order** (Sales)
   - Create order for customer
   - Add products
   - Price tiers apply automatically

3. **Dispatch Stock** (Warehouse)
   - Find approved order
   - Create Stock Out matching order
   - Mark as dispatched

4. **Review Report** (Accountant)
   - View transaction report
   - Confirm order appears
   - Check sales valuation

---

### Scenario 3: Discrepancy Resolution (20 minutes)

1. **Initial State**
   - System: 100 units of Product A

2. **Physical Count** (Auditor)
   - Count: 95 units
   - 5-unit discrepancy identified

3. **Approve Audit** (Admin)
   - Approve audit
   - System auto-creates ADJUSTMENT: -5 units

4. **Verify**
   - New inventory: 95 units
   - Adjustment transaction logged
   - Audit trail shows discrepancy

---

## Performance Tips

### For Demo/Testing:

1. **Use Modern Browser**
   - Chrome, Firefox, Safari, or Edge recommended
   - Mobile mode (F12 → Toggle Device Toolbar)

2. **Internet Connection**
   - Stable connection recommended
   - Offline mode works but syncs on reconnect

3. **Database Size**
   - Demo data includes ~500 products
   - 5000+ transactions create realistic load
   - Reporting may take 5-10 seconds on large datasets

4. **Mobile Scanning**
   - Use device camera or web camera
   - Lighting matters for barcode recognition
   - Close-up scanning works best

---

## API Integration

If building external integrations:

**Base URL:** `http://localhost:8080/api/v1`

**Authentication:**
```bash
# Login
POST /auth/login
{
  "email": "warehouse@invenaudit.local",
  "password": "wh123"
}

# Response
{
  "accessToken": "eyJhbGci...",
  "refreshToken": "eyJhbGci...",
  "expiresIn": 900
}

# Use in headers
Authorization: Bearer {accessToken}
```

**Key Endpoints:**
- `GET /products` - List products
- `GET /inventory/stock` - Current stock levels
- `POST /stock-transactions/in` - Create stock in
- `POST /stock-transactions/out` - Create stock out
- `POST /audit-sessions` - Create audit
- `GET /reports/inventory` - Inventory report

See Swagger UI at http://localhost:8080/swagger-ui.html for complete API reference.

---

## Support & Documentation

- **Source Code:** https://github.com/invenaudit/invenaudit
- **Issue Tracker:** https://github.com/invenaudit/invenaudit/issues
- **Documentation:** See `documentation/v2/` folder
- **License:** MIT

---

## Getting Help

1. **Check Logs:** `./run-demo.ps1 logs`
2. **Restart Services:** `./run-demo.ps1 restart`
3. **Reset Everything:** `./run-demo.ps1 clean` (then `up` again)
4. **Browser Console:** F12 to check for JavaScript errors
5. **API Docs:** Browse http://localhost:8080/swagger-ui.html

---

## Next Steps

After the demo:

1. **Customize Demo Data:** Edit `backend/src/main/java/com/invenaudit/config/DataSeeder.java`
2. **Deploy to Production:** Update credentials, use proper database, set up HTTPS
3. **Integrate Your Data:** Use API endpoints to sync with existing systems
4. **Extend Features:** Add custom reports, integrations, or business rules

  - admin@invenaudit.com / admin123
  - accountant@invenaudit.com / acct123 (wait, let me check the actual password)
  - sales@invenaudit.com / sales123

  admin / admin123
  - warehouse / wh123
  - auditor / audit123
  - accountant / acc123
  - sales / sales123