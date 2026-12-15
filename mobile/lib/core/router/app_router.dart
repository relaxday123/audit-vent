import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../app/app_globals.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/account/presentation/account_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/sales/presentation/pos_screen.dart';
import '../../features/sales/presentation/order_list_screen.dart';
import '../../features/sales/presentation/order_detail_screen.dart';
import '../../features/products/presentation/product_list_screen.dart';
import '../../features/products/presentation/product_form_screen.dart';
import '../../features/customers/presentation/customer_list_screen.dart';
import '../../features/customers/presentation/customer_form_screen.dart';
import '../../features/customers/presentation/customer_detail_screen.dart';
import '../../features/debt/presentation/debt_list_screen.dart';
import '../../features/debt/presentation/debt_payment_screen.dart';
import '../../features/accounting/presentation/cashbook_screen.dart';
import '../../features/accounting/presentation/cash_transaction_form_screen.dart';
import '../../features/payroll/presentation/payroll_screen.dart';
import '../../features/payroll/presentation/payroll_config_screen.dart';
import '../../features/payroll/presentation/payroll_detail_screen.dart';
import '../../features/more/presentation/more_screen.dart';
import '../../features/stock_in/presentation/stock_in_list_screen.dart';
import '../../features/stock_in/presentation/stock_in_form_screen.dart';
import '../../features/stock_out/presentation/stock_out_list_screen.dart';
import '../../features/stock_out/presentation/stock_out_form_screen.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/scanner/presentation/scanner_screen.dart';
import '../../features/audit/presentation/audit_list_screen.dart';
import '../../features/audit/presentation/audit_form_screen.dart';
import '../../features/audit/presentation/audit_detail_screen.dart';
import '../../features/reports/presentation/reports_dashboard_screen.dart';
import '../../features/reports/presentation/inventory_report_screen.dart';
import '../../features/reports/presentation/transaction_report_screen.dart';
import '../../features/reports/presentation/low_stock_screen.dart';
import '../../shared/widgets/main_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.read(authProvider);

  return GoRouter(
    navigatorKey: appNavigatorKey,
    refreshListenable: auth,
    initialLocation: '/login',
    redirect: (context, state) {
      if (auth.isLoading) {
        return null;
      }

      final isLoginRoute = state.matchedLocation == '/login';
      if (!auth.isAuthenticated) {
        return isLoginRoute ? null : '/login';
      }

      if (isLoginRoute) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          // Tab 1: Dashboard
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),

          // Tab 2: POS / Sales
          GoRoute(
            path: '/pos',
            builder: (context, state) => const POSScreen(),
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrderListScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => OrderDetailScreen(
                  orderId: state.pathParameters[
                      'id']!, // Changed from int.parse to String
                ),
              ),
            ],
          ),

          // Tab 3: Products
          GoRoute(
            path: '/products',
            builder: (context, state) => const ProductListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const ProductFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => ProductFormScreen(
                  productId: state.pathParameters['id'],
                ),
              ),
            ],
          ),

          // Tab 4: Customers
          GoRoute(
            path: '/customers',
            builder: (context, state) => const CustomerListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const CustomerFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => CustomerDetailScreen(
                  customerId: state.pathParameters[
                      'id']!, // Changed from int.parse to String
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => CustomerFormScreen(
                      customerId: state.pathParameters[
                          'id']!, // Changed from int.parse to String
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Tab 5: More menu
          GoRoute(
            path: '/more',
            builder: (context, state) => const MoreScreen(),
          ),

          // === Sub-routes accessible from More ===

          // Inventory
          GoRoute(
            path: '/inventory',
            builder: (context, state) => const InventoryScreen(),
          ),

          // Stock In
          GoRoute(
            path: '/stock-in',
            builder: (context, state) => const StockInListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const StockInFormScreen(),
              ),
            ],
          ),

          // Stock Out
          GoRoute(
            path: '/stock-out',
            builder: (context, state) => const StockOutListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const StockOutFormScreen(),
              ),
            ],
          ),

          // Debt
          GoRoute(
            path: '/debt',
            builder: (context, state) => const DebtListScreen(),
            routes: [
              GoRoute(
                path: ':customerId/pay',
                builder: (context, state) => DebtPaymentScreen(
                  customerId: state.pathParameters['customerId']!,
                ),
              ),
            ],
          ),

          // Accounting
          GoRoute(
            path: '/accounting/cashbook',
            builder: (context, state) => const CashbookScreen(),
          ),
          GoRoute(
            path: '/accounting/new',
            builder: (context, state) => const CashTransactionFormScreen(),
          ),

          // Payroll
          GoRoute(
            path: '/payroll',
            builder: (context, state) => const PayrollScreen(),
            routes: [
              GoRoute(
                path: 'config',
                builder: (context, state) => const PayrollConfigScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => PayrollDetailScreen(
                  payrollId: int.parse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),

          // Scanner
          GoRoute(
            path: '/scanner',
            builder: (context, state) => const ScannerScreen(),
          ),

          // Audit
          GoRoute(
            path: '/audit',
            builder: (context, state) => const AuditListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const AuditFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => AuditDetailScreen(
                  sessionId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),

          // Reports
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsDashboardScreen(),
            routes: [
              GoRoute(
                path: 'inventory',
                builder: (context, state) => const InventoryReportScreen(),
              ),
              GoRoute(
                path: 'transactions',
                builder: (context, state) => const TransactionReportScreen(),
              ),
              GoRoute(
                path: 'low-stock',
                builder: (context, state) => const LowStockScreen(),
              ),
            ],
          ),

          // Account
          GoRoute(
            path: '/account',
            builder: (context, state) => const AccountScreen(),
          ),
        ],
      ),
    ],
  );
});
