import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction_model.dart';
import '../remote/api_service.dart';
import 'auth_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.read(apiServiceProvider));
});

class TransactionRepository {
  final ApiService _api;

  TransactionRepository(this._api);

  Future<StockTransactionModel> createStockIn(Map<String, dynamic> data) =>
      _api.createStockIn(data);

  Future<StockTransactionModel> createStockOut(Map<String, dynamic> data) =>
      _api.createStockOut(data);

  Future<List<StockTransactionModel>> getStockInList({int page = 0}) =>
      _api.getStockInTransactions(page: page);

  Future<List<StockTransactionModel>> getStockOutList({int page = 0}) =>
      _api.getStockOutTransactions(page: page);

  Future<StockTransactionModel> approve(String id) =>
      _api.approveTransaction(id);
}
