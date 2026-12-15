import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/error/error_handler.dart';
import '../../../data/models/transaction_model.dart';
import '../providers/stock_out_providers.dart';
import '../../../shared/widgets/menu_button.dart';

class StockOutListScreen extends ConsumerWidget {
  const StockOutListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(stockOutListProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xuất kho'),
        actions: const [
          MenuButton(),
        ],
      ),
      body: transactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(ErrorHandler.handle(e))),
        data: (transactions) => transactions.isEmpty
            ? const Center(
                child: Text('Chưa có phiếu xuất kho.',
                    style: TextStyle(color: Colors.grey)))
            : RefreshIndicator(
                onRefresh: () => ref.refresh(stockOutListProvider.future),
                child: ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (ctx, i) => _TxnTile(tx: transactions[i]),
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/stock-out/new'),
        icon: const Icon(Icons.add),
        label: const Text('Phiếu xuất mới'),
      ),
    );
  }
}

class _TxnTile extends StatelessWidget {
  final StockTransactionModel tx;
  const _TxnTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    final normalizedStatus = tx.status.toUpperCase();
    final statusColor = normalizedStatus == 'APPROVED' || normalizedStatus == 'APPLIED'
        ? Colors.green
        : normalizedStatus == 'PENDING' || normalizedStatus == 'DRAFT'
            ? Colors.orange
            : Colors.grey;
    return ListTile(
      leading: CircleAvatar(
          backgroundColor: Colors.red.shade50,
          child: const Icon(Icons.arrow_upward, color: Colors.red)),
      title: Text(tx.referenceNo ?? 'Không có số phiếu'),
      subtitle: Text(
        '${tx.warehouseName} • ${tx.transactionDate} • ${tx.lines.length} mặt hàng',
      ),
      trailing: Chip(
        label: Text(tx.status,
            style: const TextStyle(fontSize: 11, color: Colors.white)),
        backgroundColor: statusColor,
        padding: EdgeInsets.zero,
      ),
    );
  }
}
