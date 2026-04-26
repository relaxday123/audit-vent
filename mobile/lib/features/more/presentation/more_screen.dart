import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/error/error_handler.dart';
import '../../../core/error/error_messages.dart';
import '../../../core/security/permissions.dart';
import '../../../features/auth/providers/auth_provider.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;
    final theme = Theme.of(context);

    return Scaffold(
      body: auth.isLoading
          ? const Center(child: CircularProgressIndicator())
          : auth.error != null
              ? const Center(child: Text('Lỗi tải dữ liệu'))
              : (() {
                  if (user == null) return const SizedBox.shrink();
                  final roles = user.roles;

                  final fullName = user.fullName.isNotEmpty
                      ? user.fullName
                      : user.email.split('@').first;
                  String initials = 'U';
                  final parts = fullName
                      .trim()
                      .split(' ')
                      .where((p) => p.isNotEmpty)
                      .toList();
                  if (parts.length >= 2) {
                    initials = (parts.first[0] + parts.last[0]).toUpperCase();
                  } else if (parts.isNotEmpty) {
                    initials = parts.first[0].toUpperCase();
                  }

                  return CustomScrollView(
                    slivers: [
                      // App bar
                      SliverAppBar(
                        pinned: true,
                        title: const Text('Thêm'),
                        forceElevated: true,
                      ),

                      // User profile header
                      SliverToBoxAdapter(
                        child: Container(
                          color: theme.colorScheme.primary,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.25),
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fullName,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      roles.join(', '),
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.settings_outlined,
                                    color: Colors.white),
                                onPressed: () => context.go('/account'),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Store info row
                      SliverToBoxAdapter(
                        child: ListTile(
                          leading: const Icon(Icons.store_outlined),
                          title: const Text('Thông tin cửa hàng'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {},
                        ),
                      ),
                      const SliverToBoxAdapter(child: Divider(height: 1)),

                      // Section: Giao dịch
                      if (Permissions.canViewSales(roles) ||
                          Permissions.canManageDebt(roles)) ...[
                        _SectionHeader('GIAO DỊCH'),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 0.9,
                            ),
                            delegate: SliverChildListDelegate([
                              if (Permissions.canViewSales(roles))
                                _GridItem(
                                    icon: Icons.receipt_long,
                                    label: 'Hóa đơn',
                                    color: Colors.indigo,
                                    route: '/orders'),
                              if (Permissions.canManageDebt(roles))
                                _GridItem(
                                    icon: Icons.account_balance_wallet,
                                    label: 'Đặt hàng',
                                    color: Colors.teal,
                                    route: '/debt'),
                              if (Permissions.canManageAccounting(roles))
                                _GridItem(
                                    icon: Icons.payments_outlined,
                                    label: 'Phiếu thu\nchi',
                                    color: Colors.green,
                                    route: '/accounting/cashbook'),
                              if (Permissions.canViewSales(roles))
                                _GridItem(
                                    icon: Icons.assignment_return_outlined,
                                    label: 'Trả hàng',
                                    color: Colors.orange,
                                    route: '/orders'),
                            ]),
                          ),
                        ),
                      ],

                      // Section: Hàng hóa
                      _SectionHeader('HÀNG HÓA'),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.9,
                          ),
                          delegate: SliverChildListDelegate([
                            _GridItem(
                                icon: Icons.inventory_2_outlined,
                                label: 'Hàng hóa',
                                color: Colors.blue,
                                route: '/products'),
                            if (Permissions.canManageStockTransactions(roles))
                              _GridItem(
                                  icon: Icons.input,
                                  label: 'Nhập hàng',
                                  color: Colors.teal,
                                  route: '/stock-in'),
                            if (Permissions.canViewInventory(roles))
                              _GridItem(
                                  icon: Icons.warehouse_outlined,
                                  label: 'Tồn kho',
                                  color: Colors.cyan,
                                  route: '/inventory'),
                            if (Permissions.canManageAudits(roles))
                              _GridItem(
                                  icon: Icons.fact_check_outlined,
                                  label: 'Kiểm kho',
                                  color: Colors.brown,
                                  route: '/audit'),
                            if (Permissions.canManageStockTransactions(roles))
                              _GridItem(
                                  icon: Icons.output,
                                  label: 'Xuất kho',
                                  color: Colors.orange,
                                  route: '/stock-out'),
                          ]),
                        ),
                      ),

                      // Section: Đối tác
                      _SectionHeader('ĐỐI TÁC'),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.9,
                          ),
                          delegate: SliverChildListDelegate([
                            if (Permissions.canManageCustomers(roles))
                              _GridItem(
                                  icon: Icons.people_outline,
                                  label: 'Khách hàng',
                                  color: Colors.indigo,
                                  route: '/customers'),
                            if (Permissions.canManageDebt(roles))
                              _GridItem(
                                  icon: Icons.account_balance,
                                  label: 'Công nợ',
                                  color: Colors.deepOrange,
                                  route: '/debt'),
                          ]),
                        ),
                      ),

                      // Section: Nhân viên
                      if (Permissions.canManagePayroll(roles)) ...[
                        _SectionHeader('NHÂN VIÊN'),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 0.9,
                            ),
                            delegate: SliverChildListDelegate([
                              _GridItem(
                                  icon: Icons.payments,
                                  label: 'Bảng lương',
                                  color: Colors.green,
                                  route: '/payroll'),
                              if (Permissions.canManagePayroll(roles))
                                _GridItem(
                                    icon: Icons.settings_outlined,
                                    label: 'Thiết lập\nlương',
                                    color: Colors.grey,
                                    route: '/payroll/config'),
                            ]),
                          ),
                        ),
                      ],

                      // Section: Báo cáo
                      if (Permissions.canViewReports(roles)) ...[
                        _SectionHeader('BÁO CÁO'),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 0.9,
                            ),
                            delegate: SliverChildListDelegate([
                              _GridItem(
                                  icon: Icons.bar_chart,
                                  label: 'Báo cáo',
                                  color: Colors.cyan,
                                  route: '/reports'),
                              if (Permissions.canViewReports(roles))
                                _GridItem(
                                    icon: Icons.book_outlined,
                                    label: 'Sổ quỹ',
                                    color: Colors.purple,
                                    route: '/accounting/cashbook'),
                            ]),
                          ),
                        ),
                      ],

                      // Section: Cài đặt
                      _SectionHeader('CÀI ĐẶT'),
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.person_outline),
                              title: const Text('Cài đặt tài khoản'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.go('/account'),
                            ),
                            if (Permissions.canManageUsers(roles))
                              ListTile(
                                leading:
                                    const Icon(Icons.manage_accounts_outlined),
                                title: const Text('Quản lý người dùng'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {},
                              ),
                            if (Permissions.canManageAudits(roles))
                              ListTile(
                                leading: const Icon(Icons.history),
                                title: const Text('Nhật ký hoạt động'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {},
                              ),
                            ListTile(
                              leading: const Icon(Icons.help_outline),
                              title: const Text('Trợ giúp & Hỗ trợ'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Trợ giúp & Hỗ trợ sắp ra mắt')),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      // Logout
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: OutlinedButton.icon(
                            onPressed: () => _showLogoutConfirm(context, ref),
                            icon: const Icon(Icons.logout, color: Colors.red),
                            label: const Text('Đăng xuất',
                                style: TextStyle(color: Colors.red)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              minimumSize: const Size(double.infinity, 48),
                            ),
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],
                  );
                })(),
    );
  }

  void _showLogoutConfirm(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hủy')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await ref.read(authProvider).logout();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(ErrorMessages.loggedOutSuccessfully),
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(ErrorHandler.handle(e))),
                );
              }
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        child: Text(
          title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
        ),
      ),
    );
  }
}

class _GridItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String route;
  const _GridItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style:
                Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 11),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
