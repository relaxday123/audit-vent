import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/dashboard_model.dart';
import '../../../data/repository/auth_repository.dart';

final dashboardSummaryProvider =
    FutureProvider.autoDispose<DashboardSummaryModel>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getDashboardSummary();
});
