import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/error/error_handler.dart';
import '../providers/customer_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');

class CustomerDetailScreen extends ConsumerWidget {
  final String customerId;  // Changed from int to String (UUID)
  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerByIdProvider(customerId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết khách hàng'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.go('/customers/$customerId/edit'),
          ),
        ],
      ),
      body: customerAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
        data: (c) {
          final debtPct = c.debtLimit > 0 ? c.totalDebt / c.debtLimit : 0.0;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        child: Text(
                            c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                            style: theme.textTheme.headlineMedium),
                      ),
                      const SizedBox(height: 12),
                      Text(c.name, style: theme.textTheme.titleLarge),
                      if (c.phone != null)
                        Text(c.phone!, style: theme.textTheme.bodyMedium),
                      if (c.email != null)
                        Text(c.email!, style: theme.textTheme.bodySmall),
                      if (c.address != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(c.address!,
                              style: theme.textTheme.bodySmall),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Công nợ', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Nợ hiện tại'),
                          Text(
                            '${_currencyFmt.format(c.totalDebt)}đ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: debtPct > 0.8 ? Colors.red : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Hạn mức'),
                          Text('${_currencyFmt.format(c.debtLimit)}đ'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: debtPct.clamp(0, 1).toDouble(),
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation(
                            debtPct > 0.8 ? Colors.red : Colors.green,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(debtPct * 100).toStringAsFixed(0)}% hạn mức',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
