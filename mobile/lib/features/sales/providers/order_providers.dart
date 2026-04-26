import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repository/auth_repository.dart';

final orderListProvider =
    FutureProvider.autoDispose<List<OrderModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getOrders();
});

final orderByIdProvider =
    FutureProvider.autoDispose.family<OrderModel, int>((ref, id) async {
  final api = ref.read(apiServiceProvider);
  return api.getOrder(id);
});
