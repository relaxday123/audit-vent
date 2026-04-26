class InventoryItemModel {
  final String productName;
  final String? productBarcode;
  final String? productSku;
  final String warehouseName;
  final String? locationCode;
  final double quantity;
  final String unit;

  InventoryItemModel({
    required this.productName,
    this.productBarcode,
    this.productSku,
    required this.warehouseName,
    this.locationCode,
    required this.quantity,
    required this.unit,
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) =>
      InventoryItemModel(
        productName: json['productName'],
        productBarcode: json['productBarcode'],
        productSku: json['productSku'],
        warehouseName: json['warehouseName'],
        locationCode: json['locationCode'],
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'],
      );
}
