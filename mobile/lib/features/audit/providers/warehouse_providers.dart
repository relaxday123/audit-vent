import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/warehouse_model.dart';
import '../../../data/repository/auth_repository.dart';

final warehouseListProvider =
    FutureProvider.autoDispose<List<WarehouseModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getWarehouses();
});
