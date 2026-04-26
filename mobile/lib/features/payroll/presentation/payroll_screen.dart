import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/error/error_handler.dart';
import '../../../data/repository/auth_repository.dart';
import '../providers/payroll_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');

class PayrollScreen extends ConsumerStatefulWidget {
  const PayrollScreen({super.key});

  @override
  ConsumerState<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends ConsumerState<PayrollScreen> {
  bool _calculating = false;

  Future<void> _calculate() async {
    setState(() => _calculating = true);
    try {
      final api = ref.read(apiServiceProvider);
      final now = DateTime.now();
      await api.calculatePayroll({
        'periodStart':
            DateTime(now.year, now.month, 1).toIso8601String().split('T')[0],
        'periodEnd': DateTime(now.year, now.month + 1, 0)
            .toIso8601String()
            .split('T')[0],
      });
      ref.invalidate(payrollListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tính lương thành công')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _calculating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final payrollAsync = ref.watch(payrollListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng lương'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/payroll/config'),
            tooltip: 'Cấu hình lương',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(payrollListProvider),
        child: payrollAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
          data: (records) {
            if (records.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Chưa có dữ liệu lương'),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: _calculating ? null : _calculate,
                      child: const Text('Tính lương tháng này'),
                    ),
                  ],
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: FilledButton(
                    onPressed: _calculating ? null : _calculate,
                    child: _calculating
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Tính lương tháng này'),
                  ),
                ),
                ...records.map((r) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(r.userName ?? 'NV #${r.userId}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold)),
                                const Spacer(),
                                if (r.isConfirmed)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text('Đã duyệt',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.green.shade800)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _PayrollRow('Lương cơ bản', r.baseSalary),
                            _PayrollRow('Doanh thu', r.totalRevenue),
                            _PayrollRow(
                                'Hoa hồng (${(r.commissionRate * 100).toStringAsFixed(0)}%)',
                                r.commissionAmount),
                            const Divider(),
                            _PayrollRow('Tổng lương', r.totalSalary,
                                bold: true),
                            if (!r.isConfirmed && r.id != null) ...[
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.tonal(
                                  onPressed: () async {
                                    try {
                                      final api = ref.read(apiServiceProvider);
                                      await api.confirmPayroll(r.id!);
                                      ref.invalidate(payrollListProvider);
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content:
                                                Text(ErrorHandler.handle(e))),
                                      );
                                    }
                                  },
                                  child: const Text('Duyệt'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PayrollRow extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;
  const _PayrollRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: bold ? FontWeight.bold : null,
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('${_currencyFmt.format(value)}đ', style: style),
        ],
      ),
    );
  }
}
