class DashboardSummaryModel {
  final double todayRevenue;
  final double totalDebt;
  final int lowStockCount;
  final int todaySalesCount;
  final List<TopProductModel> topProducts;

  DashboardSummaryModel({
    this.todayRevenue = 0,
    this.totalDebt = 0,
    this.lowStockCount = 0,
    this.todaySalesCount = 0,
    this.topProducts = const [],
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) =>
      DashboardSummaryModel(
        todayRevenue: (json['todayRevenue'] as num?)?.toDouble() ?? 0,
        totalDebt: (json['totalDebt'] as num?)?.toDouble() ?? 0,
        lowStockCount: json['lowStockCount'] as int? ?? 0,
        todaySalesCount: json['todaySalesCount'] as int? ?? 0,
        topProducts: (json['topProducts'] as List?)
                ?.map((e) => TopProductModel.fromJson(e))
                .toList() ??
            [],
      );
}

class TopProductModel {
  final String productName;
  final int quantitySold;
  final double revenue;

  TopProductModel({
    required this.productName,
    this.quantitySold = 0,
    this.revenue = 0,
  });

  factory TopProductModel.fromJson(Map<String, dynamic> json) =>
      TopProductModel(
        productName: json['productName'] as String? ?? '',
        quantitySold: json['quantitySold'] as int? ?? 0,
        revenue: (json['revenue'] as num?)?.toDouble() ?? 0,
      );
}
