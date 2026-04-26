import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/error_handler.dart';
import '../../../core/security/permissions.dart';
import '../../../data/models/auth_models.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../shared/widgets/menu_button.dart';
import '../providers/report_providers.dart';

class ReportsDashboardScreen extends ConsumerWidget {
  const ReportsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final inventoryAsync = ref.watch(inventoryReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(inventoryReportProvider),
          ),
          const MenuButton(),
        ],
      ),
      body: auth.isLoading
          ? const Center(child: CircularProgressIndicator())
          : auth.error != null
              ? Center(
                  child: Text(
                    'Không thể tải thông tin người dùng: ${ErrorHandler.handle(auth.error)}',
                  ),
                )
              : _buildBody(context, ref, inventoryAsync, auth.user),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    AsyncValue inventoryAsync,
    UserModel? user,
  ) {
    if (user == null) {
      return _buildNoAccessMessage(
        context,
        'Vui lòng đăng nhập để xem báo cáo.',
      );
    }

    if (!Permissions.canViewReports(user.roles)) {
      return _buildNoAccessMessage(
        context,
        'Vai trò của bạn không có quyền xem báo cáo. Vui lòng liên hệ quản trị viên.',
      );
    }

    return _buildReportsContent(context, ref, inventoryAsync, user);
  }

  Widget _buildNoAccessMessage(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 48, color: Colors.blue.shade300),
            const SizedBox(height: 24),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsContent(
    BuildContext context,
    WidgetRef ref,
    AsyncValue inventoryAsync,
    UserModel user,
  ) {
    final canViewSummary = Permissions.canViewReportsSummary(user.roles);
    final canViewTransactions =
        Permissions.canViewReportsTransactions(user.roles);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (canViewSummary)
          inventoryAsync.when(
            loading: () => const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (err, _) {
              final userMessage = ErrorHandler.handle(err);
              return Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.error, color: Colors.red.shade600),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              userMessage,
                              style: TextStyle(color: Colors.red.shade800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              ref.invalidate(inventoryReportProvider),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Thử lại'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            data: (report) => Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Tổng sản phẩm',
                        value: '${report.totalProducts}',
                        icon: Icons.inventory_2,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Tổng giá trị',
                        value: '₫${_formatNumber(report.totalValue)}',
                        icon: Icons.attach_money,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Tồn kho thấp',
                        value: '${report.lowStockCount}',
                        icon: Icons.warning_amber,
                        color:
                            report.lowStockCount > 0 ? Colors.red : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade600),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tóm tắt tài chính không khả dụng với vai trò của bạn.',
                        style: TextStyle(color: Colors.blue.shade800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 24),
        if (canViewTransactions) ...[
          Text('Báo cáo', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _ReportNavCard(
            title: 'Báo cáo tồn kho',
            subtitle: 'Mức tồn kho, giá trị và vị trí hiện tại',
            icon: Icons.inventory,
            onTap: () => context.push('/reports/inventory'),
          ),
          _ReportNavCard(
            title: 'Báo cáo giao dịch',
            subtitle: 'Giao dịch nhập/xuất kho theo khoảng thời gian',
            icon: Icons.receipt_long,
            onTap: () => context.push('/reports/transactions'),
          ),
          _ReportNavCard(
            title: 'Cảnh báo tồn kho thấp',
            subtitle: 'Sản phẩm dưới mức tồn kho tối thiểu',
            icon: Icons.warning_amber,
            onTap: () => context.push('/reports/low-stock'),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade600),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Báo cáo chi tiết không khả dụng với vai trò của bạn.',
                        style: TextStyle(color: Colors.blue.shade800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _formatNumber(double value) {
    if (value >= 1e9) return '${(value / 1e9).toStringAsFixed(1)}B';
    if (value >= 1e6) return '${(value / 1e6).toStringAsFixed(1)}M';
    if (value >= 1e3) return '${(value / 1e3).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _ReportNavCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ReportNavCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
