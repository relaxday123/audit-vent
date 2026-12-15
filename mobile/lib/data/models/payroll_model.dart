class PayrollRecordModel {
  final int? id;
  final int userId;
  final String? userName;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final double baseSalary;
  final double totalRevenue;
  final double commissionRate;
  final double commissionAmount;
  final double totalSalary;
  final String status;
  final int? orderCount;
  final String? confirmedByName;
  final DateTime? confirmedAt;
  final String transferStatus;
  final DateTime? transferredAt;
  final String? transferReference;

  PayrollRecordModel({
    this.id,
    required this.userId,
    this.userName,
    this.periodStart,
    this.periodEnd,
    this.baseSalary = 0,
    this.totalRevenue = 0,
    this.commissionRate = 0,
    this.commissionAmount = 0,
    this.totalSalary = 0,
    this.status = 'DRAFT',
    this.orderCount,
    this.confirmedByName,
    this.confirmedAt,
    this.transferStatus = 'PENDING',
    this.transferredAt,
    this.transferReference,
  });

  bool get isConfirmed => status == 'CONFIRMED' || confirmedAt != null;
  bool get isTransferred => transferStatus == 'TRANSFERRED';

  factory PayrollRecordModel.fromJson(Map<String, dynamic> json) =>
      PayrollRecordModel(
        id: json['id'] as int?,
        userId: json['userId'] as int? ?? 0,
        userName: (json['userName'] ?? json['fullName']) as String?,
        periodStart: _parseDate(json['periodStart']),
        periodEnd: _parseDate(json['periodEnd']),
        baseSalary: _num(json['baseSalary']),
        totalRevenue: _num(json['totalRevenue']),
        commissionRate: _num(json['commissionRate']),
        commissionAmount: _num(json['commissionAmount']),
        totalSalary: _num(json['totalSalary']),
        status: json['status'] as String? ??
            ((json['isConfirmed'] as bool? ?? false) ? 'CONFIRMED' : 'DRAFT'),
        orderCount: json['orderCount'] as int?,
        confirmedByName: json['confirmedByName'] as String?,
        confirmedAt: _parseDate(json['confirmedAt']),
        transferStatus: json['transferStatus'] as String? ?? 'PENDING',
        transferredAt: _parseDate(json['transferredAt']),
        transferReference: json['transferReference'] as String?,
      );
}

class SalaryConfigModel {
  final int userId;
  final String? userExternalId;
  final String? fullName;
  final double baseSalary;
  final double commissionRate;
  final DateTime? effectiveDate;
  final DateTime? updatedAt;
  final String? bankCode;
  final String? bankBin;
  final String? bankName;
  final String? bankAccountNumber;
  final String? bankAccountName;

  SalaryConfigModel({
    required this.userId,
    this.userExternalId,
    this.fullName,
    this.baseSalary = 0,
    this.commissionRate = 0,
    this.effectiveDate,
    this.updatedAt,
    this.bankCode,
    this.bankBin,
    this.bankName,
    this.bankAccountNumber,
    this.bankAccountName,
  });

  factory SalaryConfigModel.fromJson(Map<String, dynamic> json) =>
      SalaryConfigModel(
        userId: json['userId'] as int? ?? 0,
        userExternalId: json['userExternalId']?.toString(),
        fullName: (json['fullName'] ?? json['userName']) as String?,
        baseSalary: _num(json['baseSalary']),
        commissionRate: _num(json['commissionRate']),
        effectiveDate: _parseDate(json['effectiveDate']),
        updatedAt: _parseDate(json['updatedAt']),
        bankCode: json['bankCode'] as String?,
        bankBin: json['bankBin'] as String?,
        bankName: json['bankName'] as String?,
        bankAccountNumber: json['bankAccountNumber'] as String?,
        bankAccountName: json['bankAccountName'] as String?,
      );
}

class PayrollCalculateRequestModel {
  final DateTime periodStart;
  final DateTime periodEnd;
  final List<int>? userIds;

  PayrollCalculateRequestModel({
    required this.periodStart,
    required this.periodEnd,
    this.userIds,
  });

  Map<String, dynamic> toJson() => {
        'periodStart': _dateOnly(periodStart),
        'periodEnd': _dateOnly(periodEnd),
        if (userIds != null && userIds!.isNotEmpty) 'userIds': userIds,
      };
}

class PayrollPreviewModel {
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final DateTime? generatedAt;
  final String? calculatedBy;
  final List<PayrollRecordModel> items;
  final PayrollSummaryModel summary;

  PayrollPreviewModel({
    this.periodStart,
    this.periodEnd,
    this.generatedAt,
    this.calculatedBy,
    this.items = const [],
    required this.summary,
  });

  factory PayrollPreviewModel.fromJson(Map<String, dynamic> json) =>
      PayrollPreviewModel(
        periodStart: _parseDate(json['periodStart']),
        periodEnd: _parseDate(json['periodEnd']),
        generatedAt: _parseDate(json['generatedAt']),
        calculatedBy: json['calculatedBy'] as String?,
        items: (json['items'] as List? ?? [])
            .map((e) => PayrollRecordModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        summary: PayrollSummaryModel.fromJson(
          json['summary'] as Map<String, dynamic>? ?? const {},
        ),
      );
}

class PayrollSummaryModel {
  final int totalEmployees;
  final double totalCommission;
  final double totalSalaryPayable;

  PayrollSummaryModel({
    this.totalEmployees = 0,
    this.totalCommission = 0,
    this.totalSalaryPayable = 0,
  });

  factory PayrollSummaryModel.fromJson(Map<String, dynamic> json) =>
      PayrollSummaryModel(
        totalEmployees: json['totalEmployees'] as int? ?? 0,
        totalCommission: _num(json['totalCommission']),
        totalSalaryPayable: _num(json['totalSalaryPayable']),
      );
}

class PayrollCommissionDetailModel {
  final int orderId;
  final DateTime? orderDate;
  final DateTime? paidAt;
  final double grossAmount;
  final double returnAmount;
  final double netAmount;
  final double commissionRate;
  final double commissionEarned;

  PayrollCommissionDetailModel({
    required this.orderId,
    this.orderDate,
    this.paidAt,
    this.grossAmount = 0,
    this.returnAmount = 0,
    this.netAmount = 0,
    this.commissionRate = 0,
    this.commissionEarned = 0,
  });

  factory PayrollCommissionDetailModel.fromJson(Map<String, dynamic> json) =>
      PayrollCommissionDetailModel(
        orderId: json['orderId'] as int? ?? 0,
        orderDate: _parseDate(json['orderDate']),
        paidAt: _parseDate(json['paidAt']),
        grossAmount: _num(json['grossAmount']),
        returnAmount: _num(json['returnAmount']),
        netAmount: _num(json['netAmount']),
        commissionRate: _num(json['commissionRate']),
        commissionEarned: _num(json['commissionEarned']),
      );
}

class PayrollDetailsModel {
  final int payrollId;
  final int userId;
  final String? fullName;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final List<PayrollCommissionDetailModel> orders;
  final double totalRevenue;
  final double totalCommission;
  final double totalSalary;
  final String status;
  final String transferStatus;
  final DateTime? transferredAt;
  final String? transferReference;

  PayrollDetailsModel({
    required this.payrollId,
    required this.userId,
    this.fullName,
    this.periodStart,
    this.periodEnd,
    this.orders = const [],
    this.totalRevenue = 0,
    this.totalCommission = 0,
    this.totalSalary = 0,
    this.status = 'DRAFT',
    this.transferStatus = 'PENDING',
    this.transferredAt,
    this.transferReference,
  });

  bool get isConfirmed => status == 'CONFIRMED';
  bool get isTransferred => transferStatus == 'TRANSFERRED';

  factory PayrollDetailsModel.fromJson(Map<String, dynamic> json) =>
      PayrollDetailsModel(
        payrollId: json['payrollId'] as int? ?? 0,
        userId: json['userId'] as int? ?? 0,
        fullName: json['fullName'] as String?,
        periodStart: _parseDate(json['periodStart']),
        periodEnd: _parseDate(json['periodEnd']),
        orders: (json['orders'] as List? ?? [])
            .map((e) => PayrollCommissionDetailModel.fromJson(
                e as Map<String, dynamic>))
            .toList(),
        totalRevenue: _num(json['totalRevenue']),
        totalCommission: _num(json['totalCommission']),
        totalSalary: _num(json['totalSalary']),
        status: json['status'] as String? ?? 'DRAFT',
        transferStatus: json['transferStatus'] as String? ?? 'PENDING',
        transferredAt: _parseDate(json['transferredAt']),
        transferReference: json['transferReference'] as String?,
      );
}

class PayrollTransferModel {
  final int payrollId;
  final int userId;
  final String? userName;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final double amount;
  final String? bankCode;
  final String? bankBin;
  final String? bankName;
  final String? accountNumber;
  final String? accountName;
  final String? transferContent;
  final String? vietQrImageUrl;
  final String? vietQrDeeplinkUrl;
  final String transferStatus;
  final DateTime? transferredAt;
  final String? transferredByName;
  final String? transferReference;
  final String? transferNote;

  PayrollTransferModel({
    required this.payrollId,
    required this.userId,
    this.userName,
    this.periodStart,
    this.periodEnd,
    this.amount = 0,
    this.bankCode,
    this.bankBin,
    this.bankName,
    this.accountNumber,
    this.accountName,
    this.transferContent,
    this.vietQrImageUrl,
    this.vietQrDeeplinkUrl,
    this.transferStatus = 'PENDING',
    this.transferredAt,
    this.transferredByName,
    this.transferReference,
    this.transferNote,
  });

  bool get isTransferred => transferStatus == 'TRANSFERRED';

  factory PayrollTransferModel.fromJson(Map<String, dynamic> json) =>
      PayrollTransferModel(
        payrollId: json['payrollId'] as int? ?? 0,
        userId: json['userId'] as int? ?? 0,
        userName: json['userName'] as String?,
        periodStart: _parseDate(json['periodStart']),
        periodEnd: _parseDate(json['periodEnd']),
        amount: _num(json['amount']),
        bankCode: json['bankCode'] as String?,
        bankBin: json['bankBin'] as String?,
        bankName: json['bankName'] as String?,
        accountNumber: json['accountNumber'] as String?,
        accountName: json['accountName'] as String?,
        transferContent: json['transferContent'] as String?,
        vietQrImageUrl: json['vietQrImageUrl'] as String?,
        vietQrDeeplinkUrl: json['vietQrDeeplinkUrl'] as String?,
        transferStatus: json['transferStatus'] as String? ?? 'PENDING',
        transferredAt: _parseDate(json['transferredAt']),
        transferredByName: json['transferredByName'] as String?,
        transferReference: json['transferReference'] as String?,
        transferNote: json['transferNote'] as String?,
      );
}

String _dateOnly(DateTime date) => date.toIso8601String().split('T')[0];

double _num(dynamic value) => (value as num?)?.toDouble() ?? 0;

DateTime? _parseDate(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());
