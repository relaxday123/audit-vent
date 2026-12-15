class CustomerModel {
  final String? id;  // Changed from int? to String? (UUID from backend)
  final String? externalId;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final double debtLimit;
  final bool isActive;
  final double totalDebt;

  CustomerModel({
    this.id,
    this.externalId,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.debtLimit = 0,
    this.isActive = true,
    this.totalDebt = 0,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) => CustomerModel(
        id: json['id'] as String?,  // Changed from int? to String?
        externalId: json['externalId'] as String?,
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        address: json['address'] as String?,
        debtLimit: (json['debtLimit'] as num?)?.toDouble() ?? 0,
        isActive: json['isActive'] as bool? ?? true,
        totalDebt: (json['currentDebt'] as num?)?.toDouble() ?? 0,  // Backend uses 'currentDebt'
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (address != null) 'address': address,
        'debtLimit': debtLimit,
      };
}
