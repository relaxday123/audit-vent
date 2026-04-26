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
  final DateTime? confirmedAt;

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
    this.confirmedAt,
  });

  bool get isConfirmed => confirmedAt != null;

  factory PayrollRecordModel.fromJson(Map<String, dynamic> json) =>
      PayrollRecordModel(
        id: json['id'] as int?,
        userId: json['userId'] as int? ?? 0,
        userName: json['userName'] as String?,
        periodStart: json['periodStart'] != null
            ? DateTime.tryParse(json['periodStart'].toString())
            : null,
        periodEnd: json['periodEnd'] != null
            ? DateTime.tryParse(json['periodEnd'].toString())
            : null,
        baseSalary: (json['baseSalary'] as num?)?.toDouble() ?? 0,
        totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0,
        commissionRate: (json['commissionRate'] as num?)?.toDouble() ?? 0,
        commissionAmount: (json['commissionAmount'] as num?)?.toDouble() ?? 0,
        totalSalary: (json['totalSalary'] as num?)?.toDouble() ?? 0,
        confirmedAt: json['confirmedAt'] != null
            ? DateTime.tryParse(json['confirmedAt'].toString())
            : null,
      );
}

class SalaryConfigModel {
  final int userId;
  final String? userName;
  final double baseSalary;

  SalaryConfigModel({
    required this.userId,
    this.userName,
    this.baseSalary = 0,
  });

  factory SalaryConfigModel.fromJson(Map<String, dynamic> json) =>
      SalaryConfigModel(
        userId: json['userId'] as int? ?? 0,
        userName: json['userName'] as String?,
        baseSalary: (json['baseSalary'] as num?)?.toDouble() ?? 0,
      );
}

class CommissionConfigModel {
  final int userId;
  final String? userName;
  final double commissionRate;

  CommissionConfigModel({
    required this.userId,
    this.userName,
    this.commissionRate = 0,
  });

  factory CommissionConfigModel.fromJson(Map<String, dynamic> json) =>
      CommissionConfigModel(
        userId: json['userId'] as int? ?? 0,
        userName: json['userName'] as String?,
        commissionRate: (json['commissionRate'] as num?)?.toDouble() ?? 0,
      );
}
