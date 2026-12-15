class OrderModel {
  final String? id;  // Changed from int? to String? (UUID from backend)
  final String? externalId;
  final String? customerName;
  final int? customerId;  // Backend uses Long (int) for internal customer ID
  final DateTime? orderDate;
  final String status;
  final String paymentStatus;
  final double subtotal;
  final double discountAmount;
  final double totalAmount;
  final double paidAmount;
  final String? createdByName;
  final List<OrderItemModel> items;

  OrderModel({
    this.id,
    this.externalId,
    this.customerName,
    this.customerId,
    this.orderDate,
    this.status = 'ACTIVE',
    this.paymentStatus = 'UNPAID',
    this.subtotal = 0,
    this.discountAmount = 0,
    this.totalAmount = 0,
    this.paidAmount = 0,
    this.createdByName,
    this.items = const [],
  });

  double get debtAmount => totalAmount - paidAmount;

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as String?,  // Changed from int? to String?
        externalId: json['externalId'] as String?,
        customerName: json['customerName'] as String?,
        customerId: json['customerId'] as int?,
        orderDate: json['orderDate'] != null
            ? DateTime.tryParse(json['orderDate'].toString())
            : null,
        status: json['status'] as String? ?? 'ACTIVE',
        paymentStatus: json['paymentStatus'] as String? ?? 'UNPAID',
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
        discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
        totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
        paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
        createdByName: json['createdByName'] as String?,
        items: (json['items'] as List?)
                ?.map((e) => OrderItemModel.fromJson(e))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        if (customerId != null) 'customerId': customerId,
        'items': items.map((e) => e.toJson()).toList(),
        if (discountAmount > 0) 'discountAmount': discountAmount,
        'paymentStatus': paymentStatus,
        if (paidAmount > 0) 'paidAmount': paidAmount,
      };
}

class OrderItemModel {
  final int? id;
  final int productId;
  final String? productName;
  final String priceTier;
  final double unitPrice;
  final int quantity;
  final double discount;
  final double total;

  OrderItemModel({
    this.id,
    required this.productId,
    this.productName,
    this.priceTier = 'RETAIL',
    this.unitPrice = 0,
    required this.quantity,
    this.discount = 0,
    this.total = 0,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
        id: json['id'] as int?,
        productId: json['productId'] as int? ?? 0,
        productName: json['productName'] as String?,
        priceTier: json['priceTier'] as String? ?? 'RETAIL',
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
        quantity: json['quantity'] as int? ?? 0,
        discount: (json['discount'] as num?)?.toDouble() ?? 0,
        total: (json['total'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'priceTier': priceTier,
        'quantity': quantity,
        if (discount > 0) 'discount': discount,
      };
}
