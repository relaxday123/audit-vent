import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repository/transaction_repository.dart';

final stockInListProvider =
    FutureProvider.autoDispose<List<StockTransactionModel>>((ref) async {
  final repo = ref.read(transactionRepositoryProvider);
  return repo.getStockInList();
});

final stockOutListProvider =
    FutureProvider.autoDispose<List<StockTransactionModel>>((ref) async {
  final repo = ref.read(transactionRepositoryProvider);
  return repo.getStockOutList();
});

final createStockInProvider =
    Provider<Future<StockTransactionModel> Function(Map<String, dynamic>)>(
        (ref) {
  final repo = ref.read(transactionRepositoryProvider);
  return (data) => repo.createStockIn(data);
});
