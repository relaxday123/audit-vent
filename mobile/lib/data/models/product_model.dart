class ProductModel {
  final String id;
  final String? barcode;
  final String? sku;
  final String name;
  final String? description;
  final String baseUnit;
  final double? costPrice;
  final double? salePrice;
  final double? minStockQty;
  final double? stockQuantity;
  final String? categoryName;
  final String? imageUrl;
  final bool isActive;

  ProductModel({
    required this.id,
    this.barcode,
    this.sku,
    required this.name,
    this.description,
    required this.baseUnit,
    this.costPrice,
    this.salePrice,
    this.minStockQty,
    this.stockQuantity,
    this.categoryName,
    this.imageUrl,
    required this.isActive,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'],
        barcode: json['barcode'],
        sku: json['sku'],
        name: json['name'],
        description: json['description'],
        baseUnit: json['baseUnit'],
        costPrice: (json['costPrice'] as num?)?.toDouble(),
        salePrice: (json['salePrice'] as num?)?.toDouble(),
        minStockQty: (json['minStockQty'] as num?)?.toDouble(),
        stockQuantity: (json['stockQuantity'] as num?)?.toDouble(),
        categoryName: json['categoryName'],
        imageUrl: json['imageUrl'],
        isActive: json['isActive'] ?? true,
      );

  Map<String, dynamic> toJson() => {
        'barcode': barcode,
        'sku': sku,
        'name': name,
        'description': description,
        'baseUnit': baseUnit,
        'costPrice': costPrice,
        'salePrice': salePrice,
        'minStockQty': minStockQty,
        'imageUrl': imageUrl,
      };
}
