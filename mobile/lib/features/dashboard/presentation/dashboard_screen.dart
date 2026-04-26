import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/dashboard_providers.dart';
import '../../../core/security/permissions.dart';
import '../../../features/auth/providers/auth_provider.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _dayFmt = DateFormat('dd/MM/yyyy', 'vi_VN');

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _topProductsSortBy = 'revenue'; // revenue | quantity

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final auth = ref.watch(authProvider);
    final theme = Theme.of(context);
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tổng quan'),
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardSummaryProvider),
        child: summaryAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off,
                    size: 64, color: theme.colorScheme.outline),
                const SizedBox(height: 16),
                Text('Không thể tải dữ liệu',
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: () => ref.invalidate(dashboardSummaryProvider),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
          data: (summary) {
            final roles = auth.user?.roles ?? {};
            final canSeeFinancials = Permissions.canViewReportsSummary(roles);

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                // Date selector bar
                Container(
                  color: theme.colorScheme.surfaceContainerLow,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Hôm nay, ${_dayFmt.format(today)}',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Row(
                          children: [
                            Text('Xem theo'),
                            Icon(Icons.arrow_drop_down, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Summary cards row 1 – Invoices & Sales
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.receipt_long,
                          label: 'Hóa đơn hôm nay',
                          value: '${summary.todaySalesCount}',
                          color: theme.colorScheme.primary,
                          onTap: () => context.go('/orders'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.attach_money,
                          label: 'Doanh thu',
                          value: canSeeFinancials
                              ? '${_currencyFmt.format(summary.todayRevenue)}đ'
                              : '---',
                          color: Colors.green,
                          onTap: () => context.go('/reports'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Summary cards row 2 – Debt & Low stock
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.account_balance_wallet,
                          label: 'Tổng công nợ',
                          value: canSeeFinancials
                              ? '${_currencyFmt.format(summary.totalDebt)}đ'
                              : '---',
                          color: Colors.orange,
                          onTap: () => context.go('/debt'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.warning_amber,
                          label: 'Sắp hết hàng',
                          value: '${summary.lowStockCount}',
                          color: Colors.red,
                          onTap: () => context.go('/inventory'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Quick Actions
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Thao tác nhanh',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _QuickAction(
                        icon: Icons.add_shopping_cart,
                        label: 'Tạo đơn',
                        color: theme.colorScheme.primary,
                        onTap: () => context.go('/pos'),
                      ),
                      const SizedBox(width: 10),
                      _QuickAction(
                        icon: Icons.input,
                        label: 'Nhập kho',
                        color: Colors.teal,
                        onTap: () => context.go('/stock-in/new'),
                      ),
                      const SizedBox(width: 10),
                      _QuickAction(
                        icon: Icons.people,
                        label: 'Khách hàng',
                        color: Colors.indigo,
                        onTap: () => context.go('/customers'),
                      ),
                      const SizedBox(width: 10),
                      _QuickAction(
                        icon: Icons.account_balance_wallet,
                        label: 'Công nợ',
                        color: Colors.deepOrange,
                        onTap: () => context.go('/debt'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Top Products section
                if (summary.topProducts.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text('Hàng bán chạy',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        // Toggle sort tabs
                        Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              _SortTab(
                                label: 'Doanh thu',
                                selected: _topProductsSortBy == 'revenue',
                                onTap: () => setState(
                                    () => _topProductsSortBy = 'revenue'),
                              ),
                              _SortTab(
                                label: 'Số lượng',
                                selected: _topProductsSortBy == 'quantity',
                                onTap: () => setState(
                                    () => _topProductsSortBy = 'quantity'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: () {
                        final sorted = [...summary.topProducts];
                        if (_topProductsSortBy == 'quantity') {
                          sorted.sort((a, b) =>
                              b.quantitySold.compareTo(a.quantitySold));
                        } else {
                          sorted.sort((a, b) => b.revenue.compareTo(a.revenue));
                        }
                        return sorted
                            .take(5)
                            .map((p) => ListTile(
                                  dense: true,
                                  title: Text(p.productName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  subtitle: Text('Đã bán: ${p.quantitySold}'),
                                  trailing: Text(
                                    _topProductsSortBy == 'revenue'
                                        ? '${_currencyFmt.format(p.revenue)}đ'
                                        : '${p.quantitySold}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ))
                            .toList();
                      }(),
                    ),
                  ),
                ],

                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: color),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SortTab(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? Colors.white : null,
                fontWeight: selected ? FontWeight.bold : null,
              ),
        ),
      ),
    );
  }
}
