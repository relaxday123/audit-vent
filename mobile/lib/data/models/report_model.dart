class InventoryReportModel {
  final int totalProducts;
  final double totalValue;
  final int lowStockCount;
  final List<InventoryReportItemModel> items;

  InventoryReportModel({
    required this.totalProducts,
    required this.totalValue,
    required this.lowStockCount,
    required this.items,
  });

  factory InventoryReportModel.fromJson(Map<String, dynamic> json) =>
      InventoryReportModel(
        totalProducts: json['totalProducts'],
        totalValue: (json['totalValue'] as num).toDouble(),
        lowStockCount: json['lowStockCount'],
        items: (json['items'] as List)
            .map((e) => InventoryReportItemModel.fromJson(e))
            .toList(),
      );
}

class InventoryReportItemModel {
  final String productName;
  final String? productBarcode;
  final String? productSku;
  final String? categoryName;
  final String warehouseName;
  final String? locationCode;
  final double quantity;
  final String unit;
  final double costPrice;
  final double totalValue;
  final double? minStockQty;
  final bool belowMinimum;

  InventoryReportItemModel({
    required this.productName,
    this.productBarcode,
    this.productSku,
    this.categoryName,
    required this.warehouseName,
    this.locationCode,
    required this.quantity,
    required this.unit,
    required this.costPrice,
    required this.totalValue,
    this.minStockQty,
    required this.belowMinimum,
  });

  factory InventoryReportItemModel.fromJson(Map<String, dynamic> json) =>
      InventoryReportItemModel(
        productName: json['productName'],
        productBarcode: json['productBarcode'],
        productSku: json['productSku'],
        categoryName: json['categoryName'],
        warehouseName: json['warehouseName'],
        locationCode: json['locationCode'],
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'],
        costPrice: (json['costPrice'] as num).toDouble(),
        totalValue: (json['totalValue'] as num).toDouble(),
        minStockQty: (json['minStockQty'] as num?)?.toDouble(),
        belowMinimum: json['belowMinimum'] ?? false,
      );
}

class TransactionReportModel {
  final String fromDate;
  final String toDate;
  final int totalStockIn;
  final int totalStockOut;
  final double totalStockInValue;
  final double totalStockOutValue;
  final List<TransactionReportItemModel> items;

  TransactionReportModel({
    required this.fromDate,
    required this.toDate,
    required this.totalStockIn,
    required this.totalStockOut,
    required this.totalStockInValue,
    required this.totalStockOutValue,
    required this.items,
  });

  factory TransactionReportModel.fromJson(Map<String, dynamic> json) =>
      TransactionReportModel(
        fromDate: json['fromDate'],
        toDate: json['toDate'],
        totalStockIn: json['totalStockIn'],
        totalStockOut: json['totalStockOut'],
        totalStockInValue: (json['totalStockInValue'] as num).toDouble(),
        totalStockOutValue: (json['totalStockOutValue'] as num).toDouble(),
        items: (json['items'] as List)
            .map((e) => TransactionReportItemModel.fromJson(e))
            .toList(),
      );
}

class TransactionReportItemModel {
  final String? referenceNo;
  final String transactionType;
  final String status;
  final String warehouseName;
  final String? supplierName;
  final String transactionDate;
  final String createdByName;
  final int lineCount;
  final double totalValue;

  TransactionReportItemModel({
    this.referenceNo,
    required this.transactionType,
    required this.status,
    required this.warehouseName,
    this.supplierName,
    required this.transactionDate,
    required this.createdByName,
    required this.lineCount,
    required this.totalValue,
  });

  factory TransactionReportItemModel.fromJson(Map<String, dynamic> json) =>
      TransactionReportItemModel(
        referenceNo: json['referenceNo'],
        transactionType: json['transactionType'],
        status: json['status'],
        warehouseName: json['warehouseName'],
        supplierName: json['supplierName'],
        transactionDate: json['transactionDate'],
        createdByName: json['createdByName'],
        lineCount: json['lineCount'],
        totalValue: (json['totalValue'] as num).toDouble(),
      );
}
