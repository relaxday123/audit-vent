import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inventory_model.dart';
import '../remote/api_service.dart';
import 'auth_repository.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepository(ref.read(apiServiceProvider));
});

class InventoryRepository {
  final ApiService _api;

  InventoryRepository(this._api);

  Future<List<InventoryItemModel>> getStock({int? warehouseId}) async {
    return await _api.getStock(warehouseId: warehouseId);
  }
}
