class StockTransactionModel {
  final String id;
  final String transactionType;
  final String status;
  final String? referenceNo;
  final String warehouseName;
  final String? toWarehouseName;
  final String? supplierName;
  final String? note;
  final String transactionDate;
  final String createdByName;
  final String? approvedByName;
  final String? approvedAt;
  final String createdAt;
  final List<TransactionLineModel> lines;

  StockTransactionModel({
    required this.id,
    required this.transactionType,
    required this.status,
    this.referenceNo,
    required this.warehouseName,
    this.toWarehouseName,
    this.supplierName,
    this.note,
    required this.transactionDate,
    required this.createdByName,
    this.approvedByName,
    this.approvedAt,
    required this.createdAt,
    required this.lines,
  });

  factory StockTransactionModel.fromJson(Map<String, dynamic> json) =>
      StockTransactionModel(
        id: json['id'],
        transactionType: json['transactionType'],
        status: json['status'],
        referenceNo: json['referenceNo'],
        warehouseName: json['warehouseName'],
        toWarehouseName: json['toWarehouseName'],
        supplierName: json['supplierName'],
        note: json['note'],
        transactionDate: json['transactionDate'],
        createdByName: json['createdByName'],
        approvedByName: json['approvedByName'],
        approvedAt: json['approvedAt'],
        createdAt: json['createdAt'],
        lines: (json['lines'] as List)
            .map((e) => TransactionLineModel.fromJson(e))
            .toList(),
      );
}

class TransactionLineModel {
  final int id;
  final String productName;
  final String? productBarcode;
  final double quantity;
  final String unit;
  final double? unitCost;
  final double? totalCost;
  final String? locationCode;
  final String? note;

  TransactionLineModel({
    required this.id,
    required this.productName,
    this.productBarcode,
    required this.quantity,
    required this.unit,
    this.unitCost,
    this.totalCost,
    this.locationCode,
    this.note,
  });

  factory TransactionLineModel.fromJson(Map<String, dynamic> json) =>
      TransactionLineModel(
        id: json['id'],
        productName: json['productName'],
        productBarcode: json['productBarcode'],
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'],
        unitCost: (json['unitCost'] as num?)?.toDouble(),
        totalCost: (json['totalCost'] as num?)?.toDouble(),
        locationCode: json['locationCode'],
        note: json['note'],
      );
}
