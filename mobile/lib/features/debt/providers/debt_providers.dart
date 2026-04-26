import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/debt_model.dart';
import '../../../data/repository/auth_repository.dart';

final debtListProvider =
    FutureProvider.autoDispose<List<DebtModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getDebts();
});

final debtPaymentHistoryProvider = FutureProvider.autoDispose
    .family<List<DebtPaymentModel>, int>((ref, customerId) async {
  final api = ref.read(apiServiceProvider);
  return api.getDebtPaymentHistory(customerId);
});
