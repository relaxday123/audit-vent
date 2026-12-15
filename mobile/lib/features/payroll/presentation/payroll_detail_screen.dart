import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_handler.dart';
import '../providers/payroll_providers.dart';
import 'payroll_transfer_sheet.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _dateFmt = DateFormat('dd/MM/yyyy');
final _dateTimeFmt = DateFormat('dd/MM/yyyy HH:mm');

class PayrollDetailScreen extends ConsumerWidget {
  final int payrollId;

  const PayrollDetailScreen({super.key, required this.payrollId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(payrollDetailsProvider(payrollId));

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết bảng lương')),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
        data: (detail) => RefreshIndicator(
          onRefresh: () async =>
              ref.invalidate(payrollDetailsProvider(payrollId)),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              detail.fullName ?? 'NV #${detail.userId}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          _StatusChip(
                            confirmed: detail.isConfirmed,
                            transferred: detail.isTransferred,
                          ),
                        ],
                      ),
                      if (detail.periodStart != null &&
                          detail.periodEnd != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${_dateFmt.format(detail.periodStart!)} - ${_dateFmt.format(detail.periodEnd!)}',
                        ),
                      ],
                      const Divider(height: 24),
                      _MoneyRow('Doanh thu tính HH', detail.totalRevenue),
                      _MoneyRow('Hoa hồng', detail.totalCommission),
                      _MoneyRow('Tổng lương', detail.totalSalary, bold: true),
                      if (detail.isConfirmed && detail.totalSalary > 0) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: detail.isTransferred
                                ? null
                                : () => showPayrollTransferSheet(
                                      context,
                                      ref,
                                      payrollId: payrollId,
                                    ),
                            icon: Icon(detail.isTransferred
                                ? Icons.check_circle_outline
                                : Icons.account_balance),
                            label: Text(detail.isTransferred
                                ? 'Đã chuyển khoản'
                                : 'Chuyển khoản'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Đơn hàng đóng góp hoa hồng',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (detail.orders.isEmpty)
                const Text('Không có đơn hàng trong kỳ')
              else
                ...detail.orders.map(
                  (order) => Card(
                    child: ExpansionTile(
                      title: Text('Đơn #${order.orderId}'),
                      subtitle: Text(
                        order.paidAt != null
                            ? 'Thanh toán: ${_dateTimeFmt.format(order.paidAt!)}'
                            : 'Chưa có ngày thanh toán',
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      children: [
                        if (order.orderDate != null)
                          _DateRow('Ngày bán', order.orderDate!),
                        _MoneyRow('Tổng đơn', order.grossAmount),
                        _MoneyRow('Trả hàng', order.returnAmount),
                        _MoneyRow('Doanh thu thực', order.netAmount),
                        _MoneyRow(
                          'Hoa hồng (${(order.commissionRate * 100).toStringAsFixed(2)}%)',
                          order.commissionEarned,
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool confirmed;
  final bool transferred;

  const _StatusChip({required this.confirmed, required this.transferred});

  @override
  Widget build(BuildContext context) {
    final color = transferred
        ? Colors.blue
        : confirmed
            ? Colors.green
            : Colors.orange;
    final label = transferred
        ? 'Đã chuyển'
        : confirmed
            ? 'Đã xác nhận'
            : 'Nháp';
    return Chip(
      label: Text(label),
      backgroundColor: color.shade100,
      labelStyle: TextStyle(color: color.shade800),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;

  const _MoneyRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(fontWeight: bold ? FontWeight.bold : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text('${_currencyFmt.format(value)}đ', style: style),
        ],
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final DateTime value;

  const _DateRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(_dateFmt.format(value)),
        ],
      ),
    );
  }
}
