class CashTransactionModel {
  final int? id;
  final String transactionType; // RECEIPT or PAYMENT
  final double amount;
  final String? description;
  final DateTime? transactionDate;
  final String? createdByName;

  CashTransactionModel({
    this.id,
    required this.transactionType,
    required this.amount,
    this.description,
    this.transactionDate,
    this.createdByName,
  });

  bool get isReceipt => transactionType == 'RECEIPT';

  factory CashTransactionModel.fromJson(Map<String, dynamic> json) =>
      CashTransactionModel(
        id: json['id'] as int?,
        transactionType: json['transactionType'] as String? ?? 'RECEIPT',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        description: json['description'] as String?,
        transactionDate: json['transactionDate'] != null
            ? DateTime.tryParse(json['transactionDate'].toString())
            : null,
        createdByName: json['createdByName'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'transactionType': transactionType,
        'amount': amount,
        if (description != null) 'description': description,
        if (transactionDate != null)
          'transactionDate': transactionDate!.toIso8601String(),
      };
}

class CashbookSummaryModel {
  final double totalReceipts;
  final double totalPayments;
  final double netBalance;

  CashbookSummaryModel({
    this.totalReceipts = 0,
    this.totalPayments = 0,
    this.netBalance = 0,
  });

  factory CashbookSummaryModel.fromJson(Map<String, dynamic> json) =>
      CashbookSummaryModel(
        totalReceipts: (json['totalReceipts'] as num?)?.toDouble() ?? 0,
        totalPayments: (json['totalPayments'] as num?)?.toDouble() ?? 0,
        netBalance: (json['netBalance'] as num?)?.toDouble() ?? 0,
      );
}
