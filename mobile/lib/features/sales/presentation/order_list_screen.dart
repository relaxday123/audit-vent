import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/error/error_handler.dart';
import '../../../data/models/order_model.dart';
import '../providers/order_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _dateFmt = DateFormat('dd/MM/yyyy HH:mm');
final _dayFmt = DateFormat('dd/MM/yyyy');

String _dateLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final d = DateTime(date.year, date.month, date.day);
  if (d == today) return 'HÔM NAY ${_dayFmt.format(date)}';
  if (d == yesterday) return 'HÔM QUA ${_dayFmt.format(date)}';
  final weekdays = [
    '',
    'THỨ HAI',
    'THỨ BA',
    'THỨ TƯ',
    'THỨ NĂM',
    'THỨ SÁU',
    'THỨ BẢY',
    'CHỦ NHẬT'
  ];
  return '${weekdays[date.weekday]} ${_dayFmt.format(date)}';
}

String _paymentLabel(String paymentStatus) {
  switch (paymentStatus) {
    case 'PAID':
      return 'Tiền mặt';
    case 'PARTIAL':
      return 'Thanh toán một phần';
    case 'UNPAID':
      return 'Ghi nợ';
    default:
      return paymentStatus;
  }
}

class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(orderListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hóa đơn'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.sort), onPressed: () {}),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(orderListProvider),
        child: ordersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
          data: (orders) {
            if (orders.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.receipt_long_outlined,
                        size: 64, color: theme.colorScheme.outline),
                    const SizedBox(height: 16),
                    Text('Chưa có hóa đơn', style: theme.textTheme.titleMedium),
                  ],
                ),
              );
            }

            // Calculate summary
            final totalAmount =
                orders.fold<double>(0, (s, o) => s + o.totalAmount);

            // Group orders by date
            final grouped = <String, List<OrderModel>>{};
            for (final order in orders) {
              final key = order.orderDate != null
                  ? _dateLabel(order.orderDate!)
                  : 'KHÔNG RÕ NGÀY';
              grouped.putIfAbsent(key, () => []).add(order);
            }

            return CustomScrollView(
              slivers: [
                // Summary bar
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    color: theme.colorScheme.surfaceContainerLow,
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.calendar_month, size: 16),
                            label: const Text('Tháng này'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Tổng tiền hàng ${_currencyFmt.format(totalAmount)}đ / ${orders.length} hóa đơn',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Grouped order list
                for (final entry in grouped.entries) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(
                        entry.key,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.outline,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _OrderCard(order: entry.value[i]),
                      childCount: entry.value.length,
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/pos'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPaid = order.paymentStatus == 'PAID';
    final isCancelled = order.status == 'CANCELLED';

    Color statusColor;
    String statusText;
    if (isCancelled) {
      statusColor = Colors.grey;
      statusText = 'Đã hủy';
    } else if (isPaid) {
      statusColor = Colors.green;
      statusText = 'Đã TT';
    } else {
      statusColor = Colors.orange;
      statusText = 'Chưa TT';
    }

    final String productSummary;
    if (order.items.isNotEmpty) {
      final first = order.items.first;
      final rest = order.items.length - 1;
      productSummary = rest > 0
          ? '${first.productName ?? 'Sản phẩm'} x${first.quantity} +$rest mặt hàng khác'
          : '${first.productName ?? 'Sản phẩm'} x${first.quantity}';
    } else {
      productSummary = '';
    }

    return Card(
      child: InkWell(
        onTap: () {
          if (order.id != null) context.go('/orders/${order.id}');
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.customerName ?? 'Khách lẻ',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusText,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  if (order.orderDate != null) ...[
                    Text(
                      _dateFmt.format(order.orderDate!),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.outline),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (order.externalId != null || order.id != null) ...[
                    Text(
                      order.externalId ??
                          'HD${order.id?.toString().padLeft(6, '0')}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.outline),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    _paymentLabel(order.paymentStatus),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline),
                  ),
                ],
              ),
              if (productSummary.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  productSummary,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${_currencyFmt.format(order.totalAmount)}đ',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
