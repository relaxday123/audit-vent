import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/report_providers.dart';
import '../../../core/error/error_handler.dart';

class LowStockScreen extends ConsumerWidget {
  const LowStockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lowStockAsync = ref.watch(lowStockReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cảnh báo tồn kho thấp'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(lowStockReportProvider),
          ),
        ],
      ),
      body: lowStockAsync.when(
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
                  onPressed: () => ref.invalidate(lowStockReportProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          );
        },
        data: (items) => items.isEmpty
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, size: 64, color: Colors.green),
                    SizedBox(height: 12),
                    Text('Tất cả tồn kho đều ở mức an toàn!',
                        style: TextStyle(fontSize: 16)),
                  ],
                ),
              )
            : Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    color: Colors.red.shade50,
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber, color: Colors.red),
                        const SizedBox(width: 12),
                        Text(
                          '${items.length} sản phẩm dưới mức tồn kho tối thiểu',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.red.shade100,
                              child: const Icon(Icons.warning,
                                  color: Colors.red, size: 20),
                            ),
                            title: Text(item.productName),
                            subtitle: Text(
                              '${item.warehouseName}\n'
                              'Hiện tại: ${item.quantity} ${item.unit} • Tối thiểu: ${item.minStockQty ?? 0}',
                            ),
                            isThreeLine: true,
                            trailing: Text(
                              '${item.quantity.toStringAsFixed(0)}/${item.minStockQty?.toStringAsFixed(0) ?? "?"}',
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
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
