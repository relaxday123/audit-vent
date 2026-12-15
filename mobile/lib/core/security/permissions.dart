/// Role-Based Access Control (RBAC) with granular UI-level permissions
/// Based on SRS v2.0 Permission Matrix
///
/// Permission Matrix from SRS:
/// | Feature | Admin | Sales | Accountant |
/// |---------|:-----:|:-----:|:----------:|
/// | Xem sản phẩm / Scan barcode | ✔ | ✔ | ✔ |
/// | Nhập kho / Điều chỉnh kho | ✔ | | ✔ |
/// | Xem tồn kho | ✔ | ✔ | ✔ |
/// | Kiểm kho (Audit) | ✔ | | ✔ |
/// | Tạo hóa đơn / Bán | ✔ | ✔ | |
/// | Xem hóa đơn | ✔ | ✔ (of own) | ✔ |
/// | Báo cáo | ✔ | ✔ | ✔ |
class Permissions {
  Permissions._();

  // ==================== Feature Level (from SRS v2.0) ====================

  /// Xem sản phẩm / Scan barcode: All (Admin, Sales, Accountant)
  static const List<String> productViewers = ['ADMIN', 'ACCOUNTANT', 'SALES'];

  /// Nhập kho / Điều chỉnh kho: Admin, Accountant only
  static const List<String> inventoryManagers = ['ADMIN', 'ACCOUNTANT'];

  /// Xem tồn kho: All (Admin, Sales, Accountant)
  static const List<String> inventoryViewers = ['ADMIN', 'ACCOUNTANT', 'SALES'];

  /// Stock In/Out (Nhập/Xuất kho): Admin, Accountant only
  static const List<String> stockTransactionManagers = ['ADMIN', 'ACCOUNTANT'];

  /// Kiểm kho (Audit/Stock Take): Admin, Accountant only
  static const List<String> auditManagers = ['ADMIN', 'ACCOUNTANT'];

  /// Tạo hóa đơn / Bán POS: Admin, Sales
  static const List<String> salesManagers = ['ADMIN', 'SALES'];

  /// Xem hóa đơn: All (but Sales only see their own)
  static const List<String> salesViewers = ['ADMIN', 'ACCOUNTANT', 'SALES'];

  /// Báo cáo / Dashboard: All (Admin, Sales, Accountant)
  static const List<String> reportsViewers = ['ADMIN', 'ACCOUNTANT', 'SALES'];

  /// Customer management: Admin, Sales, Accountant
  static const List<String> customerManagers = ['ADMIN', 'SALES', 'ACCOUNTANT'];

  /// Debt management: Admin, Sales, Accountant
  static const List<String> debtManagers = ['ADMIN', 'SALES', 'ACCOUNTANT'];

  /// Accounting: Admin, Accountant
  static const List<String> accountingManagers = ['ADMIN', 'ACCOUNTANT'];

  /// Payroll: Admin, Accountant manage; Sales can view own payroll
  static const List<String> payrollManagers = ['ADMIN', 'ACCOUNTANT'];
  static const List<String> payrollViewers = ['ADMIN', 'ACCOUNTANT', 'SALES'];

  /// Dashboard: All
  static const List<String> dashboardViewers = ['ADMIN', 'ACCOUNTANT', 'SALES'];

  /// User management: Admin only
  static const List<String> userManagers = ['ADMIN'];

  // ==================== Component Level (Reports) ====================

  /// Summary cards (financial totals, costs): Admin, Accountant only
  static const List<String> reportsSummarySectionViewers = [
    'ADMIN',
    'ACCOUNTANT'
  ];

  /// Transaction details section: All
  static const List<String> reportsTransactionSectionViewers = [
    'ADMIN',
    'ACCOUNTANT',
    'SALES'
  ];

  /// Export/download functionality: Admin, Accountant only
  static const List<String> reportsExportViewers = ['ADMIN', 'ACCOUNTANT'];

  /// Edit/modify reports: Admin, Accountant only
  static const List<String> reportsEditers = ['ADMIN', 'ACCOUNTANT'];

  // ==================== Feature Level Methods ====================

  /// Check if user can view/scan products (Xem sản phẩm / Scan barcode)
  static bool canViewProducts(Set<String> userRoles) {
    return userRoles.any((role) => productViewers.contains(role.toUpperCase()));
  }

  /// Check if user can manage inventory (Nhập/Xuất kho, Điều chỉnh kho)
  static bool canManageInventory(Set<String> userRoles) {
    return userRoles
        .any((role) => inventoryManagers.contains(role.toUpperCase()));
  }

  /// Check if user can view inventory levels (Xem tồn kho)
  static bool canViewInventory(Set<String> userRoles) {
    return userRoles
        .any((role) => inventoryViewers.contains(role.toUpperCase()));
  }

  /// Check if user can manage stock transactions (Stock In/Out)
  static bool canManageStockTransactions(Set<String> userRoles) {
    return userRoles
        .any((role) => stockTransactionManagers.contains(role.toUpperCase()));
  }

  /// Check if user can manage audits (Kiểm kho / Stock Take)
  static bool canManageAudits(Set<String> userRoles) {
    return userRoles.any((role) => auditManagers.contains(role.toUpperCase()));
  }

  /// Check if user can create sales/orders (Tạo hóa đơn / Bán)
  static bool canCreateSales(Set<String> userRoles) {
    return userRoles.any((role) => salesManagers.contains(role.toUpperCase()));
  }

  /// Check if user can view sales/orders (Xem hóa đơn)
  static bool canViewSales(Set<String> userRoles) {
    return userRoles.any((role) => salesViewers.contains(role.toUpperCase()));
  }

  /// Check if user can view reports (Báo cáo / Dashboard)
  static bool canViewReports(Set<String> userRoles) {
    return userRoles.any((role) => reportsViewers.contains(role.toUpperCase()));
  }

  /// Check if user can manage customers
  static bool canManageCustomers(Set<String> userRoles) {
    return userRoles
        .any((role) => customerManagers.contains(role.toUpperCase()));
  }

  /// Check if user can manage debt
  static bool canManageDebt(Set<String> userRoles) {
    return userRoles.any((role) => debtManagers.contains(role.toUpperCase()));
  }

  /// Check if user can manage accounting
  static bool canManageAccounting(Set<String> userRoles) {
    return userRoles
        .any((role) => accountingManagers.contains(role.toUpperCase()));
  }

  /// Check if user can manage payroll
  static bool canManagePayroll(Set<String> userRoles) {
    return userRoles
        .any((role) => payrollManagers.contains(role.toUpperCase()));
  }

  /// Check if user can view payroll (Sales see own payroll only)
  static bool canViewPayroll(Set<String> userRoles) {
    return userRoles.any((role) => payrollViewers.contains(role.toUpperCase()));
  }

  /// Check if user can view dashboard
  static bool canViewDashboard(Set<String> userRoles) {
    return userRoles
        .any((role) => dashboardViewers.contains(role.toUpperCase()));
  }

  /// Check if user can manage users
  static bool canManageUsers(Set<String> userRoles) {
    return userRoles.any((role) => userManagers.contains(role.toUpperCase()));
  }

  /// Check if user has any role
  static bool hasRole(Set<String> userRoles, String requiredRole) {
    return userRoles
        .any((role) => role.toUpperCase() == requiredRole.toUpperCase());
  }

  // ==================== Component Level Methods (Reports) ====================

  /// Check if user can view financial summary section (Admin, Accountant only)
  static bool canViewReportsSummary(Set<String> userRoles) {
    return userRoles.any(
        (role) => reportsSummarySectionViewers.contains(role.toUpperCase()));
  }

  /// Check if user can view transaction details section
  static bool canViewReportsTransactions(Set<String> userRoles) {
    return userRoles.any((role) =>
        reportsTransactionSectionViewers.contains(role.toUpperCase()));
  }

  /// Check if user can export/download reports (Admin, Accountant only)
  static bool canExportReports(Set<String> userRoles) {
    return userRoles
        .any((role) => reportsExportViewers.contains(role.toUpperCase()));
  }

  /// Check if user can edit/modify reports (Admin, Accountant only)
  static bool canEditReports(Set<String> userRoles) {
    return userRoles.any((role) => reportsEditers.contains(role.toUpperCase()));
  }

  // ==================== Navigation ====================

  /// Define which navigation items should be visible for each role
  static bool shouldShowNavItem(Set<String> userRoles, String navItem) {
    switch (navItem.toLowerCase()) {
      case 'products':
        return canViewProducts(userRoles);
      case 'inventory':
        // Show if user can view OR manage inventory
        return canViewInventory(userRoles) || canManageInventory(userRoles);
      case 'stock-in':
      case 'stock-out':
        return canManageStockTransactions(userRoles);
      case 'sales':
      case 'orders':
        return canViewSales(userRoles);
      case 'audit':
        return canManageAudits(userRoles);
      case 'payroll':
        return canViewPayroll(userRoles);
      default:
        return true; // Show by default
    }
  }

  // ==================== Component Visibility ====================

  /// Get visibility for a report component
  static bool canSeeReportComponent(
      Set<String> userRoles, String componentName) {
    switch (componentName.toLowerCase()) {
      case 'summary':
      case 'financial_summary':
        return canViewReportsSummary(userRoles);
      case 'transactions':
      case 'transaction_details':
        return canViewReportsTransactions(userRoles);
      case 'export':
      case 'download':
        return canExportReports(userRoles);
      case 'edit':
      case 'modify':
        return canEditReports(userRoles);
      default:
        return true;
    }
  }

  // ==================== Role Information ====================

  /// Get user-friendly role name
  static String getRoleName(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return 'Administrator';
      case 'ACCOUNTANT':
        return 'Accountant';
      case 'WAREHOUSE':
        return 'Warehouse Manager';
      case 'AUDITOR':
        return 'Auditor';
      case 'SALES':
        return 'Sales Representative';
      default:
        return role;
    }
  }

  /// Get permission matrix for debugging/admin UI
  static Map<String, Map<String, bool>> getPermissionMatrix(
      Set<String> userRoles) {
    return {
      'products': {
        'view': canViewProducts(userRoles),
      },
      'inventory': {
        'view': canViewInventory(userRoles),
        'manage': canManageInventory(userRoles),
      },
      'stockTransactions': {
        'manage': canManageStockTransactions(userRoles),
      },
      'sales': {
        'view': canViewSales(userRoles),
        'create': canCreateSales(userRoles),
      },
      'audit': {
        'manage': canManageAudits(userRoles),
      },
      'reports': {
        'view': canViewReports(userRoles),
        'viewSummary': canViewReportsSummary(userRoles),
        'viewTransactions': canViewReportsTransactions(userRoles),
        'export': canExportReports(userRoles),
        'edit': canEditReports(userRoles),
      },
    };
  }
}
