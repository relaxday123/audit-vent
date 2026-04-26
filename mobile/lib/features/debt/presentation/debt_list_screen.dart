import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/error/error_handler.dart';
import '../providers/debt_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');

class DebtListScreen extends ConsumerWidget {
  const DebtListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debtsAsync = ref.watch(debtListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Công nợ')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(debtListProvider),
        child: debtsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
          data: (debts) {
            if (debts.isEmpty) {
              return const Center(child: Text('Không có công nợ'));
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: debts.length,
              itemBuilder: (ctx, i) {
                final d = debts[i];
                final pct = d.debtPercentage;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: pct > 0.8 ? Colors.red.shade100 : null,
                      child: Icon(
                        Icons.person,
                        color: pct > 0.8 ? Colors.red : null,
                      ),
                    ),
                    title: Text(d.customerName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (d.customerPhone != null) Text(d.customerPhone!),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct.clamp(0, 1),
                            minHeight: 6,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation(
                              pct > 0.8 ? Colors.red : Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${_currencyFmt.format(d.totalDebt)}đ',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: pct > 0.8 ? Colors.red : null,
                          ),
                        ),
                        Text(
                          '/ ${_currencyFmt.format(d.debtLimit)}đ',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                    onTap: () => context.go('/debt/${d.customerId}/pay'),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
