import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/report_providers.dart';
import '../../../core/error/error_handler.dart';

class InventoryReportScreen extends ConsumerWidget {
  const InventoryReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(inventoryReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo tồn kho'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(inventoryReportProvider),
          ),
        ],
      ),
      body: reportAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) {
          final userMessage = ErrorHandler.handle(err);
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error, size: 48, color: Colors.red.shade300),
                const SizedBox(height: 16),
                Text(
                  userMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(inventoryReportProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          );
        },
        data: (report) => Column(
          children: [
            // Summary bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatColumn(
                      label: 'Sản phẩm', value: '${report.totalProducts}'),
                  _StatColumn(
                    label: 'Tổng giá trị',
                    value: '₫${report.totalValue.toStringAsFixed(0)}',
                  ),
                  _StatColumn(
                    label: 'Tồn kho thấp',
                    value: '${report.lowStockCount}',
                    isWarning: report.lowStockCount > 0,
                  ),
                ],
              ),
            ),
            // Items list
            Expanded(
              child: report.items.isEmpty
                  ? const Center(child: Text('Không có dữ liệu tồn kho'))
                  : ListView.builder(
                      itemCount: report.items.length,
                      itemBuilder: (context, index) {
                        final item = report.items[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: item.belowMinimum
                                ? Colors.red.shade100
                                : Colors.green.shade100,
                            child: Icon(
                              item.belowMinimum
                                  ? Icons.warning
                                  : Icons.inventory_2,
                              color:
                                  item.belowMinimum ? Colors.red : Colors.green,
                              size: 20,
                            ),
                          ),
                          title: Text(item.productName),
                          subtitle: Text(
                            '${item.warehouseName}'
                            '${item.categoryName != null ? ' • ${item.categoryName}' : ''}'
                            '\nSL: ${item.quantity} ${item.unit} • Giá trị: ₫${item.totalValue.toStringAsFixed(0)}',
                          ),
                          isThreeLine: true,
                          trailing: item.belowMinimum
                              ? Tooltip(
                                  message:
                                      'Dưới mức tối thiểu (${item.minStockQty})',
                                  child: const Icon(Icons.warning,
                                      color: Colors.red, size: 20),
                                )
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool isWarning;

  const _StatColumn(
      {required this.label, required this.value, this.isWarning = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isWarning ? Colors.red : null,
            )),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
