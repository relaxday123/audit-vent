import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_handler.dart';
import '../../../data/models/payroll_model.dart';
import '../../../data/repository/auth_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/payroll_providers.dart';
import 'payroll_transfer_sheet.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _dateFmt = DateFormat('dd/MM/yyyy');

class PayrollScreen extends ConsumerStatefulWidget {
  const PayrollScreen({super.key});

  @override
  ConsumerState<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends ConsumerState<PayrollScreen> {
  late DateTime _periodStart;
  late DateTime _periodEnd;
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _periodStart = DateTime(now.year, now.month, 1);
    _periodEnd = DateTime(now.year, now.month, now.day);
  }

  bool _hasRole(Set<String> roles, String role) =>
      roles.any((r) => r.toUpperCase() == role);

  Future<void> _pickPeriod() async {
    final today = DateTime.now();
    final lastDate = DateTime(today.year, today.month, today.day);
    final initialStart =
        _periodStart.isAfter(lastDate) ? lastDate : _periodStart;
    final initialEnd = _periodEnd.isAfter(lastDate) ? lastDate : _periodEnd;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: lastDate,
      initialDateRange: DateTimeRange(
        start: initialStart.isAfter(initialEnd) ? initialEnd : initialStart,
        end: initialEnd,
      ),
    );
    if (picked == null) return;
    setState(() {
      _periodStart = picked.start;
      _periodEnd = picked.end;
    });
  }

  Future<void> _calculate() async {
    await ref.read(payrollCalculatorProvider.notifier).calculate(
          PayrollCalculateRequestModel(
            periodStart: _periodStart,
            periodEnd: _periodEnd,
          ),
        );

    final state = ref.read(payrollCalculatorProvider);
    if (!mounted) return;
    if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ErrorHandler.handle(state.error!))),
      );
      return;
    }

    ref.invalidate(payrollListProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã tính bảng lương nháp')),
    );
  }

  Future<void> _confirmAll(List<PayrollRecordModel> items) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận bảng lương?'),
        content: const Text(
          'Sau khi xác nhận, bảng lương không thể sửa hoặc xóa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _confirming = true);
    try {
      final api = ref.read(apiServiceProvider);
      int? firstTransferPayrollId;
      for (final item in items.where((e) => !e.isConfirmed && e.id != null)) {
        final confirmed = await api.confirmPayroll(item.id!);
        if (firstTransferPayrollId == null &&
            confirmed.totalSalary > 0 &&
            confirmed.id != null) {
          firstTransferPayrollId = confirmed.id;
        }
      }
      ref.invalidate(payrollListProvider);
      ref.read(payrollCalculatorProvider.notifier).clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã xác nhận bảng lương')),
      );
      if (firstTransferPayrollId != null) {
        await showPayrollTransferSheet(
          context,
          ref,
          payrollId: firstTransferPayrollId,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorHandler.handle(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final roles = auth.user?.roles ?? const <String>{};
    final isSales = _hasRole(roles, 'SALES');
    final isAdmin = _hasRole(roles, 'ADMIN');
    final isAccountant = _hasRole(roles, 'ACCOUNTANT');
    final listAsync =
        ref.watch(isSales ? myPayrollProvider : payrollListProvider);
    final calcState = ref.watch(payrollCalculatorProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isSales ? 'Lương của tôi' : 'Bảng lương'),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => context.go('/payroll/config'),
              tooltip: 'Cấu hình lương',
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myPayrollProvider);
          ref.invalidate(payrollListProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (isAccountant) ...[
              _CalculatorCard(
                periodStart: _periodStart,
                periodEnd: _periodEnd,
                isLoading: calcState.isLoading,
                onPickPeriod: _pickPeriod,
                onCalculate: _calculate,
              ),
              if (calcState.preview != null) ...[
                const SizedBox(height: 16),
                _PreviewCard(
                  preview: calcState.preview!,
                  confirming: _confirming,
                  onConfirm: () => _confirmAll(calcState.preview!.items),
                ),
              ],
              const SizedBox(height: 16),
            ],
            Text(
              'Danh sách bảng lương',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            listAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, _) => Text(ErrorHandler.handle(err)),
              data: (records) {
                if (records.isEmpty) {
                  return const Text('Chưa có dữ liệu lương');
                }
                return Column(
                  children: records
                      .map(
                        (r) => _PayrollRecordCard(
                          record: r,
                          onTransfer: isAccountant &&
                                  r.id != null &&
                                  r.isConfirmed &&
                                  r.totalSalary > 0
                              ? () => showPayrollTransferSheet(
                                    context,
                                    ref,
                                    payrollId: r.id!,
                                  )
                              : null,
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CalculatorCard extends StatelessWidget {
  final DateTime periodStart;
  final DateTime periodEnd;
  final bool isLoading;
  final VoidCallback onPickPeriod;
  final VoidCallback onCalculate;

  const _CalculatorCard({
    required this.periodStart,
    required this.periodEnd,
    required this.isLoading,
    required this.onPickPeriod,
    required this.onCalculate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tính lương', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.date_range),
              title: Text(
                '${_dateFmt.format(periodStart)} - ${_dateFmt.format(periodEnd)}',
              ),
              trailing: TextButton(
                onPressed: onPickPeriod,
                child: const Text('Đổi kỳ'),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isLoading ? null : onCalculate,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.calculate_outlined),
                label: const Text('Tính lương'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final PayrollPreviewModel preview;
  final bool confirming;
  final VoidCallback onConfirm;

  const _PreviewCard({
    required this.preview,
    required this.confirming,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context)
          .colorScheme
          .primaryContainer
          .withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bảng lương nháp',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'NV',
                    value: preview.summary.totalEmployees.toString(),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Hoa hồng',
                    value:
                        '${_currencyFmt.format(preview.summary.totalCommission)}đ',
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Phải trả',
                    value:
                        '${_currencyFmt.format(preview.summary.totalSalaryPayable)}đ',
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...preview.items
                .map((e) => _PayrollRecordCard(record: e, compact: true)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed:
                    confirming || preview.items.isEmpty ? null : onConfirm,
                child: Text(
                  confirming ? 'Đang xác nhận...' : 'Xác nhận bảng lương',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _PayrollRecordCard extends StatelessWidget {
  final PayrollRecordModel record;
  final bool compact;
  final VoidCallback? onTransfer;

  const _PayrollRecordCard({
    required this.record,
    this.compact = false,
    this.onTransfer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: compact ? 6 : 10),
      child: InkWell(
        onTap: record.id == null
            ? null
            : () => context.go('/payroll/${record.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      record.userName ?? 'NV #${record.userId}',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  _StatusChip(record: record),
                ],
              ),
              if (record.periodStart != null && record.periodEnd != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${_dateFmt.format(record.periodStart!)} - ${_dateFmt.format(record.periodEnd!)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 8),
              _PayrollRow('Lương cứng', record.baseSalary),
              _PayrollRow('Doanh thu', record.totalRevenue),
              _PayrollRow(
                'Hoa hồng (${(record.commissionRate * 100).toStringAsFixed(2)}%)',
                record.commissionAmount,
              ),
              const Divider(),
              _PayrollRow('Tổng lương', record.totalSalary, bold: true),
              if (onTransfer != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: record.isTransferred ? null : onTransfer,
                    icon: Icon(record.isTransferred
                        ? Icons.check_circle_outline
                        : Icons.account_balance),
                    label: Text(record.isTransferred
                        ? 'Đã chuyển khoản'
                        : 'Chuyển khoản'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final PayrollRecordModel record;

  const _StatusChip({required this.record});

  @override
  Widget build(BuildContext context) {
    final isTransferred = record.isTransferred;
    final color = isTransferred
        ? Colors.blue
        : record.isConfirmed
            ? Colors.green
            : Colors.orange;
    final label = isTransferred
        ? 'Đã chuyển'
        : record.isConfirmed
            ? 'Đã xác nhận'
            : 'Nháp';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.shade100,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, color: color.shade800)),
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
    final style = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(fontWeight: bold ? FontWeight.bold : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: style)),
          Text('${_currencyFmt.format(value)}đ', style: style),
        ],
      ),
    );
  }
}
