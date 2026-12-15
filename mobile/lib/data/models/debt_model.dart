class DebtModel {
  final String customerId;
  final String customerName;
  final String? customerPhone;
  final double totalDebt;
  final double debtLimit;

  DebtModel({
    required this.customerId,
    required this.customerName,
    this.customerPhone,
    this.totalDebt = 0,
    this.debtLimit = 0,
  });

  double get debtPercentage => debtLimit > 0 ? (totalDebt / debtLimit) : 0;

  factory DebtModel.fromJson(Map<String, dynamic> json) => DebtModel(
        customerId: json['customerId']?.toString() ?? '',
        customerName: json['customerName'] as String? ?? '',
        customerPhone: json['customerPhone'] as String?,
        totalDebt: (json['totalDebt'] as num?)?.toDouble() ?? 0,
        debtLimit: (json['debtLimit'] as num?)?.toDouble() ?? 0,
      );
}

class DebtPaymentModel {
  final int? id;
  final double amount;
  final String? note;
  final DateTime? paidAt;
  final String? createdByName;

  DebtPaymentModel({
    this.id,
    required this.amount,
    this.note,
    this.paidAt,
    this.createdByName,
  });

  factory DebtPaymentModel.fromJson(Map<String, dynamic> json) =>
      DebtPaymentModel(
        id: json['id'] as int?,
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        note: json['note'] as String?,
        paidAt: json['paidAt'] != null
            ? DateTime.tryParse(json['paidAt'].toString())
            : null,
        createdByName: json['createdByName'] as String?,
      );
}
