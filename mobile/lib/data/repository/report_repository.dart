import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/report_model.dart';
import '../remote/api_service.dart';
import 'auth_repository.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(ref.read(apiServiceProvider));
});

class ReportRepository {
  final ApiService _api;

  ReportRepository(this._api);

  Future<InventoryReportModel> getInventoryReport({int? warehouseId}) =>
      _api.getInventoryReport(warehouseId: warehouseId);

  Future<List<InventoryReportItemModel>> getLowStockReport() =>
      _api.getLowStockReport();

  Future<TransactionReportModel> getTransactionReport(
          String fromDate, String toDate) =>
      _api.getTransactionReport(fromDate, toDate);
}
