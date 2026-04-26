import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/error/error_handler.dart';
import '../providers/inventory_providers.dart';
import '../../../shared/widgets/menu_button.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryAsync = ref.watch(inventoryListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tồn kho'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(inventoryListProvider),
          ),
          const MenuButton(),
        ],
      ),
      body: inventoryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(ErrorHandler.handle(err))),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Không có dữ liệu tồn kho'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: item.quantity > 0
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                        child: Icon(
                          Icons.inventory_2,
                          color: item.quantity > 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(item.productName),
                      subtitle: Text(
                        '${item.warehouseName}${item.locationCode != null ? ' • ${item.locationCode}' : ''}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            item.quantity.toStringAsFixed(
                                item.quantity.truncateToDouble() ==
                                        item.quantity
                                    ? 0
                                    : 1),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(item.unit,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
