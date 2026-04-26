class WarehouseModel {
  final String id;
  final String name;
  final String code;
  final String? address;
  final bool isActive;

  WarehouseModel({
    required this.id,
    required this.name,
    required this.code,
    this.address,
    required this.isActive,
  });

  factory WarehouseModel.fromJson(Map<String, dynamic> json) => WarehouseModel(
        id: json['id'].toString(),
        name: json['name'],
        code: json['code'],
        address: json['address'],
        isActive: json['isActive'] ?? true,
      );
}
