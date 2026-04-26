import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/inventory_model.dart';
import '../../../data/repository/inventory_repository.dart';

final inventoryListProvider =
    FutureProvider.autoDispose<List<InventoryItemModel>>((ref) async {
  final repo = ref.read(inventoryRepositoryProvider);
  return repo.getStock();
});
