import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_handler.dart';
import '../../../core/security/permissions.dart';
import '../../../data/repository/auth_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../providers/order_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _dateFmt = DateFormat('dd/MM/yyyy HH:mm');

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;  // Changed from int to String (UUID)

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderByIdProvider(orderId));
    final auth = ref.watch(authProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text('Đơn hàng #$orderId')),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
        data: (order) => ListView(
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
                        Text('Khách hàng: ', style: theme.textTheme.bodyMedium),
                        Text(
                          order.customerName ?? 'Khách lẻ',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (order.orderDate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child:
                            Text('Ngày: ${_dateFmt.format(order.orderDate!)}'),
                      ),
                    if (order.createdByName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('Tạo bởi: ${order.createdByName}'),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _StatusBadge(
                          label: order.status,
                          isActive: order.status == 'ACTIVE',
                        ),
                        const SizedBox(width: 8),
                        _StatusBadge(
                          label: order.paymentStatus == 'PAID'
                              ? 'Đã TT'
                              : 'Chưa TT',
                          isActive: order.paymentStatus == 'PAID',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Chi tiết sản phẩm', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final item in order.items)
                    ListTile(
                      title: Text(
                        item.productName ?? 'Sản phẩm #${item.productId}',
                      ),
                      subtitle: Text(
                        '${item.priceTier} - ${_currencyFmt.format(item.unitPrice)}đ x ${item.quantity}',
                      ),
                      trailing: Text(
                        '${_currencyFmt.format(item.total)}đ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _TotalRow('Tạm tính', order.subtotal),
                    if (order.discountAmount > 0)
                      _TotalRow('Giảm giá', -order.discountAmount),
                    const Divider(),
                    _TotalRow('Tổng cộng', order.totalAmount, bold: true),
                    _TotalRow('Đã thanh toán', order.paidAmount),
                    if (order.debtAmount > 0)
                      _TotalRow('Công nợ', order.debtAmount, color: Colors.red),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (order.status == 'ACTIVE' &&
                auth.user != null &&
                Permissions.hasRole(auth.user!.roles, 'ADMIN'))
              FilledButton.tonal(
                onPressed: () => _confirmCancel(context, ref),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red.shade100,
                  foregroundColor: Colors.red.shade800,
                ),
                child: const Text('Hủy đơn hàng'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hủy đơn hàng?'),
        content: const Text(
          'Thao tác này sẽ hoàn lại tồn kho và không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Không'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hủy đơn'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final api = ref.read(apiServiceProvider);
        await api.cancelOrder(orderId);
        ref.invalidate(orderByIdProvider(orderId));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã hủy đơn hàng')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ErrorHandler.handle(e))),
          );
        }
      }
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final bool isActive;

  const _StatusBadge({required this.label, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.shade100 : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.green.shade800 : Colors.grey.shade700,
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool bold;
  final Color? color;

  const _TotalRow(this.label, this.amount, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: bold ? FontWeight.bold : null,
          color: color,
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('${_currencyFmt.format(amount)}đ', style: style),
        ],
      ),
    );
  }
}
