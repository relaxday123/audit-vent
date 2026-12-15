import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/payroll_model.dart';
import '../../../data/remote/api_service.dart';
import '../../../data/repository/auth_repository.dart';

final payrollListProvider =
    FutureProvider.autoDispose<List<PayrollRecordModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getPayrolls();
});

final myPayrollProvider =
    FutureProvider.autoDispose<List<PayrollRecordModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getMyPayrolls();
});

final payrollDetailsProvider = FutureProvider.autoDispose
    .family<PayrollDetailsModel, int>((ref, id) async {
  final api = ref.read(apiServiceProvider);
  return api.getPayrollDetails(id);
});

final payrollSalaryConfigsProvider =
    FutureProvider.autoDispose<List<SalaryConfigModel>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getSalaryConfigs();
});

class PayrollCalculatorState {
  final bool isLoading;
  final PayrollPreviewModel? preview;
  final String? error;

  const PayrollCalculatorState(
      {this.isLoading = false, this.preview, this.error});

  factory PayrollCalculatorState.initial() => const PayrollCalculatorState();

  PayrollCalculatorState copyWith({
    bool? isLoading,
    PayrollPreviewModel? preview,
    String? error,
  }) {
    return PayrollCalculatorState(
      isLoading: isLoading ?? this.isLoading,
      preview: preview ?? this.preview,
      error: error,
    );
  }
}

class PayrollCalculatorNotifier extends StateNotifier<PayrollCalculatorState> {
  PayrollCalculatorNotifier(this._api)
      : super(PayrollCalculatorState.initial());

  final ApiService _api;

  Future<void> calculate(PayrollCalculateRequestModel request) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final preview = await _api.calculatePayroll(request);
      state = PayrollCalculatorState(
          isLoading: false, preview: preview, error: null);
    } catch (e) {
      state = PayrollCalculatorState(isLoading: false, error: e.toString());
    }
  }

  void clear() {
    state = PayrollCalculatorState.initial();
  }
}

final payrollCalculatorProvider = StateNotifierProvider.autoDispose<
    PayrollCalculatorNotifier, PayrollCalculatorState>((ref) {
  final api = ref.read(apiServiceProvider);
  return PayrollCalculatorNotifier(api);
});
