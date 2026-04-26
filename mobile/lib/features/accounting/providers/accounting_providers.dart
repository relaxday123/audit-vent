import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/accounting_model.dart';
import '../../../data/repository/auth_repository.dart';

final cashbookProvider =
    FutureProvider.autoDispose<List<CashTransactionModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getCashbook();
});

final cashbookSummaryProvider =
    FutureProvider.autoDispose<CashbookSummaryModel>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getCashbookSummary();
});
