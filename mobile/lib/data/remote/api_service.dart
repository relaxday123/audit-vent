import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../models/auth_models.dart';
import '../models/product_model.dart';
import '../models/inventory_model.dart';
import '../models/transaction_model.dart';
import '../models/audit_model.dart';
import '../models/report_model.dart';
import '../models/warehouse_model.dart';
import '../models/customer_model.dart';
import '../models/order_model.dart';
import '../models/debt_model.dart';
import '../models/accounting_model.dart';
import '../models/payroll_model.dart';
import '../models/dashboard_model.dart';

final _logger = Logger();

class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  // =================== Auth ===================

  Future<AuthResponse> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return AuthResponse.fromJson(response.data);
  }

  Future<AuthResponse> refreshToken(String refreshToken) async {
    final response = await _dio.post('/auth/refresh', data: {
      'refreshToken': refreshToken,
    });
    return AuthResponse.fromJson(response.data);
  }

  // =================== Products ===================

  Future<List<ProductModel>> getProducts({int page = 0, int size = 50}) async {
    final response = await _dio.get('/products', queryParameters: {
      'page': page,
      'size': size,
    });
    final content = response.data['content'] as List;
    return content.map((e) => ProductModel.fromJson(e)).toList();
  }

  Future<ProductModel> getProductByBarcode(String barcode) async {
    final response = await _dio.get('/products/barcode/$barcode');
    return ProductModel.fromJson(response.data);
  }

  Future<ProductModel> getProductById(String id) async {
    final response = await _dio.get('/products/$id');
    return ProductModel.fromJson(response.data);
  }

  Future<ProductModel> createProduct(Map<String, dynamic> data) async {
    final response = await _dio.post('/products', data: data);
    return ProductModel.fromJson(response.data);
  }

  Future<ProductModel> updateProduct(
      String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/products/$id', data: data);
    return ProductModel.fromJson(response.data);
  }

  Future<void> deleteProduct(String id) async {
    await _dio.delete('/products/$id');
  }

  // =================== Inventory ===================

  Future<List<InventoryItemModel>> getStock({int? warehouseId}) async {
    final queryParams = <String, dynamic>{};
    if (warehouseId != null) queryParams['warehouseId'] = warehouseId;
    final response =
        await _dio.get('/inventory/stock', queryParameters: queryParams);
    return (response.data as List)
        .map((e) => InventoryItemModel.fromJson(e))
        .toList();
  }

  // =================== Stock Transactions ===================

  Future<StockTransactionModel> createStockIn(Map<String, dynamic> data) async {
    final response = await _dio.post('/stock-transactions/in', data: data);
    return StockTransactionModel.fromJson(response.data);
  }

  Future<StockTransactionModel> createStockOut(
      Map<String, dynamic> data) async {
    final response = await _dio.post('/stock-transactions/out', data: data);
    return StockTransactionModel.fromJson(response.data);
  }

  Future<List<StockTransactionModel>> getStockInTransactions(
      {int page = 0}) async {
    final response = await _dio.get('/stock-transactions/in', queryParameters: {
      'page': page,
      'size': 20,
    });
    final content = response.data['content'] as List;
    return content.map((e) => StockTransactionModel.fromJson(e)).toList();
  }

  Future<List<StockTransactionModel>> getStockOutTransactions(
      {int page = 0}) async {
    final response =
        await _dio.get('/stock-transactions/out', queryParameters: {
      'page': page,
      'size': 20,
    });
    final content = response.data['content'] as List;
    return content.map((e) => StockTransactionModel.fromJson(e)).toList();
  }

  Future<StockTransactionModel> approveTransaction(String id) async {
    final response = await _dio.post('/stock-transactions/$id/approve');
    return StockTransactionModel.fromJson(response.data);
  }

  // =================== Audit Sessions ===================

  Future<List<AuditSessionModel>> getAuditSessions({int page = 0}) async {
    final response = await _dio.get('/audit-sessions', queryParameters: {
      'page': page,
      'size': 20,
    });
    final content = response.data['content'] as List;
    return content.map((e) => AuditSessionModel.fromJson(e)).toList();
  }

  Future<AuditSessionModel> getAuditSession(String id) async {
    final response = await _dio.get('/audit-sessions/$id');
    return AuditSessionModel.fromJson(response.data);
  }

  Future<AuditSessionModel> createAuditSession(
      Map<String, dynamic> data) async {
    final response = await _dio.post('/audit-sessions', data: data);
    return AuditSessionModel.fromJson(response.data);
  }

  Future<AuditSessionModel> recordAuditCount(
      String sessionId, Map<String, dynamic> data) async {
    final response =
        await _dio.post('/audit-sessions/$sessionId/count', data: data);
    return AuditSessionModel.fromJson(response.data);
  }

  Future<AuditSessionModel> submitAuditForReview(String sessionId) async {
    final response =
        await _dio.post('/audit-sessions/$sessionId/submit-review');
    return AuditSessionModel.fromJson(response.data);
  }

  Future<AuditSessionModel> approveAuditSession(String sessionId) async {
    final response = await _dio.post('/audit-sessions/$sessionId/approve');
    return AuditSessionModel.fromJson(response.data);
  }

  // =================== Reports ===================

  Future<InventoryReportModel> getInventoryReport({int? warehouseId}) async {
    final queryParams = <String, dynamic>{};
    if (warehouseId != null) queryParams['warehouseId'] = warehouseId;
    final response =
        await _dio.get('/reports/inventory', queryParameters: queryParams);
    return InventoryReportModel.fromJson(response.data);
  }

  Future<List<InventoryReportItemModel>> getLowStockReport() async {
    final response = await _dio.get('/reports/low-stock');
    return (response.data as List)
        .map((e) => InventoryReportItemModel.fromJson(e))
        .toList();
  }

  Future<TransactionReportModel> getTransactionReport(
      String fromDate, String toDate) async {
    final response = await _dio.get('/reports/transactions', queryParameters: {
      'fromDate': fromDate,
      'toDate': toDate,
    });
    return TransactionReportModel.fromJson(response.data);
  }

  // =================== Warehouses ===================

  Future<List<WarehouseModel>> getWarehouses() async {
    final response = await _dio.get('/warehouses');
    final data = response.data;
    final items = data is List ? data : (data['content'] as List? ?? []);
    return (items)
        .map((e) => WarehouseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // =================== Customers ===================

  Future<List<CustomerModel>> getCustomers(
      {int page = 0, int size = 50, String? search}) async {
    final params = <String, dynamic>{'page': page, 'size': size};
    if (search != null && search.isNotEmpty) params['search'] = search;
    final response = await _dio.get('/customers', queryParameters: params);
    final data = response.data;
    final items = data is List ? data : (data['content'] as List? ?? []);
    return items.map((e) => CustomerModel.fromJson(e)).toList();
  }

  Future<CustomerModel> getCustomer(String id) async {
    // Changed from int to String
    final response = await _dio.get('/customers/$id');
    return CustomerModel.fromJson(response.data);
  }

  Future<CustomerModel> createCustomer(Map<String, dynamic> data) async {
    final response = await _dio.post('/customers', data: data);
    return CustomerModel.fromJson(response.data);
  }

  Future<CustomerModel> updateCustomer(
      String id, Map<String, dynamic> data) async {
    // Changed from int to String
    final response = await _dio.put('/customers/$id', data: data);
    return CustomerModel.fromJson(response.data);
  }

  Future<void> deactivateCustomer(String id) async {
    // Changed from int to String
    await _dio.delete('/customers/$id');
  }

  // =================== Orders ===================

  Future<List<OrderModel>> getOrders(
      {int page = 0, int size = 20, String? status}) async {
    final params = <String, dynamic>{'page': page, 'size': size};
    if (status != null) params['status'] = status;
    final response = await _dio.get('/orders', queryParameters: params);
    final data = response.data;
    final items = data is List ? data : (data['content'] as List? ?? []);
    return items.map((e) => OrderModel.fromJson(e)).toList();
  }

  Future<OrderModel> getOrder(String id) async {
    // Changed from int to String
    final response = await _dio.get('/orders/$id');
    return OrderModel.fromJson(response.data);
  }

  Future<OrderModel> createOrder(Map<String, dynamic> data) async {
    _logger.i('Creating order with items: ${data['items']?.length ?? 0}');
    try {
      final response = await _dio.post('/orders', data: data);
      _logger.i('Order created successfully: ${response.data['id']}');
      return OrderModel.fromJson(response.data);
    } catch (e) {
      _logger.e('Failed to create order', error: e);
      rethrow;
    }
  }

  Future<void> cancelOrder(String id) async {
    // Changed from int to String
    await _dio.delete('/orders/$id');
  }

  // =================== Debt ===================

  Future<List<DebtModel>> getDebts() async {
    final response = await _dio.get('/debt');
    final data = response.data;
    final items = data is List ? data : (data['content'] as List? ?? []);
    return items.map((e) => DebtModel.fromJson(e)).toList();
  }

  Future<List<DebtPaymentModel>> getDebtPaymentHistory(
      String customerId) async {
    final response = await _dio.get('/debt/$customerId/payments');
    final data = response.data;
    final items = data is List ? data : (data['content'] as List? ?? []);
    return items.map((e) => DebtPaymentModel.fromJson(e)).toList();
  }

  Future<void> recordDebtPayment(
      String customerId, Map<String, dynamic> data) async {
    await _dio.post('/debt/payment', data: {
      ...data,
      'customerId': customerId,
    });
  }

  // =================== Accounting ===================

  Future<List<CashTransactionModel>> getCashbook(
      {String? fromDate, String? toDate, int page = 0}) async {
    final now = DateTime.now();
    final defaultFrom =
        DateTime(now.year, now.month, 1).toIso8601String().split('T')[0];
    final defaultTo =
        DateTime(now.year, now.month + 1, 0).toIso8601String().split('T')[0];
    final params = <String, dynamic>{
      'page': page,
      'size': 50,
      'startDate': fromDate ?? defaultFrom,
      'endDate': toDate ?? defaultTo,
    };
    final response =
        await _dio.get('/accounting/cashbook', queryParameters: params);
    final data = response.data;
    final items = data is List ? data : (data['content'] as List? ?? []);
    return items.map((e) => CashTransactionModel.fromJson(e)).toList();
  }

  Future<CashbookSummaryModel> getCashbookSummary(
      {String? fromDate, String? toDate}) async {
    final now = DateTime.now();
    final defaultFrom =
        DateTime(now.year, now.month, 1).toIso8601String().split('T')[0];
    final defaultTo =
        DateTime(now.year, now.month + 1, 0).toIso8601String().split('T')[0];
    final params = <String, dynamic>{
      'startDate': fromDate ?? defaultFrom,
      'endDate': toDate ?? defaultTo,
    };
    final response =
        await _dio.get('/accounting/cashbook/summary', queryParameters: params);
    return CashbookSummaryModel.fromJson(response.data);
  }

  Future<CashTransactionModel> createReceipt(Map<String, dynamic> data) async {
    final response = await _dio.post('/accounting/receipts', data: data);
    return CashTransactionModel.fromJson(response.data);
  }

  Future<CashTransactionModel> createPayment(Map<String, dynamic> data) async {
    final response = await _dio.post('/accounting/payments', data: data);
    return CashTransactionModel.fromJson(response.data);
  }

  // =================== Payroll ===================

  Future<List<PayrollRecordModel>> getPayrolls(
      {String? periodStart, String? periodEnd}) async {
    final params = <String, dynamic>{};
    if (periodStart != null) params['periodStart'] = periodStart;
    if (periodEnd != null) params['periodEnd'] = periodEnd;
    final response = await _dio.get('/payroll', queryParameters: params);
    final data = response.data;
    final items = data is List ? data : (data['content'] as List? ?? []);
    return items.map((e) => PayrollRecordModel.fromJson(e)).toList();
  }

  Future<List<PayrollRecordModel>> getMyPayrolls() async {
    final response = await _dio.get('/payroll/me');
    final data = response.data;
    final items = data is List ? data : (data['content'] as List? ?? []);
    return items.map((e) => PayrollRecordModel.fromJson(e)).toList();
  }

  Future<PayrollRecordModel> getPayroll(int id) async {
    final response = await _dio.get('/payroll/$id');
    return PayrollRecordModel.fromJson(response.data);
  }

  Future<PayrollDetailsModel> getPayrollDetails(int id) async {
    final response = await _dio.get('/payroll/$id/details');
    return PayrollDetailsModel.fromJson(response.data);
  }

  Future<PayrollPreviewModel> calculatePayroll(
      PayrollCalculateRequestModel request) async {
    final response =
        await _dio.post('/payroll/calculate', data: request.toJson());
    return PayrollPreviewModel.fromJson(response.data);
  }

  Future<PayrollRecordModel> confirmPayroll(int id) async {
    final response = await _dio.post('/payroll/$id/confirm');
    return PayrollRecordModel.fromJson(response.data);
  }

  Future<PayrollTransferModel> getPayrollTransfer(int id,
      {String? payingBankApp}) async {
    final response = await _dio.get('/payroll/$id/transfer', queryParameters: {
      if (payingBankApp != null && payingBankApp.isNotEmpty)
        'payingBankApp': payingBankApp,
    });
    return PayrollTransferModel.fromJson(response.data);
  }

  Future<PayrollTransferModel> markPayrollTransferred(
      int id, Map<String, dynamic> data) async {
    final response =
        await _dio.post('/payroll/$id/transfer/mark-transferred', data: data);
    return PayrollTransferModel.fromJson(response.data);
  }

  Future<void> deleteDraftPayroll(int id) async {
    await _dio.delete('/payroll/$id');
  }

  Future<List<SalaryConfigModel>> getSalaryConfigs() async {
    final response = await _dio.get('/payroll/salary-config');
    final data = response.data;
    final items = data is List ? data : (data['content'] as List? ?? []);
    return items.map((e) => SalaryConfigModel.fromJson(e)).toList();
  }

  Future<SalaryConfigModel> getSalaryConfig(int userId) async {
    final response = await _dio.get('/payroll/salary-config/$userId');
    return SalaryConfigModel.fromJson(response.data);
  }

  Future<SalaryConfigModel> updateSalaryConfig(
      int userId, Map<String, dynamic> data) async {
    final response =
        await _dio.put('/payroll/salary-config/$userId', data: data);
    return SalaryConfigModel.fromJson(response.data);
  }

  Future<void> updateUserBankAccount(
      String userExternalId, Map<String, dynamic> data) async {
    await _dio.patch('/users/$userExternalId/bank-account', data: data);
  }

  // =================== Dashboard ===================

  Future<DashboardSummaryModel> getDashboardSummary() async {
    final response = await _dio.get('/dashboard');
    return DashboardSummaryModel.fromJson(response.data);
  }
}
