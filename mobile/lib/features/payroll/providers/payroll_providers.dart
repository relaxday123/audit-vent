import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/payroll_model.dart';
import '../../../data/repository/auth_repository.dart';

final payrollListProvider =
    FutureProvider.autoDispose<List<PayrollRecordModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getPayrolls();
});
