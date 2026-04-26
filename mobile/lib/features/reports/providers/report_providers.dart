import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/report_model.dart';
import '../../../data/repository/report_repository.dart';

final inventoryReportProvider =
    FutureProvider.autoDispose<InventoryReportModel>((ref) async {
  final repo = ref.read(reportRepositoryProvider);
  return repo.getInventoryReport();
});

final lowStockReportProvider =
    FutureProvider.autoDispose<List<InventoryReportItemModel>>((ref) async {
  final repo = ref.read(reportRepositoryProvider);
  return repo.getLowStockReport();
});
