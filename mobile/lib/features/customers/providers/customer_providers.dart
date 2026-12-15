import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/customer_model.dart';
import '../../../data/repository/auth_repository.dart';

final customerListProvider =
    FutureProvider.autoDispose<List<CustomerModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getCustomers();
});

final customerByIdProvider =
    FutureProvider.autoDispose.family<CustomerModel, String>((ref, id) async {  // Changed from int to String
  final api = ref.read(apiServiceProvider);
  return api.getCustomer(id);
});
