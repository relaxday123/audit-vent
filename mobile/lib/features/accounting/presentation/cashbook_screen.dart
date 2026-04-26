import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/error/error_handler.dart';
import '../providers/accounting_providers.dart';

final _currencyFmt = NumberFormat('#,###', 'vi_VN');
final _dateFmt = DateFormat('dd/MM/yyyy');

class CashbookScreen extends ConsumerWidget {
  const CashbookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(cashbookSummaryProvider);
    final cashbookAsync = ref.watch(cashbookProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sổ quỹ')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(cashbookSummaryProvider);
          ref.invalidate(cashbookProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Summary
            summaryAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text(ErrorHandler.handle(err)),
              data: (summary) => Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: 'Thu',
                      value: summary.totalReceipts,
                      color: Colors.green,
                      icon: Icons.arrow_downward,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Chi',
                      value: summary.totalPayments,
                      color: Colors.red,
                      icon: Icons.arrow_upward,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Tồn',
                      value: summary.netBalance,
                      color: Colors.blue,
                      icon: Icons.account_balance_wallet,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Text('Giao dịch', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),

            cashbookAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text(ErrorHandler.handle(err)),
              data: (transactions) {
                if (transactions.isEmpty)
                  return const Text('Chưa có giao dịch');
                return Column(
                  children: transactions
                      .map((t) => Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: t.isReceipt
                                    ? Colors.green.shade100
                                    : Colors.red.shade100,
                                child: Icon(
                                  t.isReceipt
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color:
                                      t.isReceipt ? Colors.green : Colors.red,
                                ),
                              ),
                              title: Text(t.description ??
                                  (t.isReceipt ? 'Thu' : 'Chi')),
                              subtitle: t.transactionDate != null
                                  ? Text(_dateFmt.format(t.transactionDate!))
                                  : null,
                              trailing: Text(
                                '${t.isReceipt ? "+" : "-"}${_currencyFmt.format(t.amount)}đ',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      t.isReceipt ? Colors.green : Colors.red,
                                ),
                              ),
                            ),
                          ))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/accounting/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;
  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            Text(
              '${NumberFormat('#,###', 'vi_VN').format(value)}đ',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
