class AuditSessionModel {
  final String id;
  final String name;
  final String status;
  final String warehouseName;
  final String startDate;
  final String? endDate;
  final String? notes;
  final String createdByName;
  final String? approvedByName;
  final String createdAt;
  final int totalLines;
  final int countedLines;
  final List<AuditLineModel>? lines;

  AuditSessionModel({
    required this.id,
    required this.name,
    required this.status,
    required this.warehouseName,
    required this.startDate,
    this.endDate,
    this.notes,
    required this.createdByName,
    this.approvedByName,
    required this.createdAt,
    required this.totalLines,
    required this.countedLines,
    this.lines,
  });

  factory AuditSessionModel.fromJson(Map<String, dynamic> json) =>
      AuditSessionModel(
        id: json['id'],
        name: json['name'],
        status: json['status'],
        warehouseName: json['warehouseName'],
        startDate: json['startDate'],
        endDate: json['endDate'],
        notes: json['notes'],
        createdByName: json['createdByName'],
        approvedByName: json['approvedByName'],
        createdAt: json['createdAt'],
        totalLines: json['totalLines'] ?? 0,
        countedLines: json['countedLines'] ?? 0,
        lines: json['lines'] != null
            ? (json['lines'] as List)
                .map((e) => AuditLineModel.fromJson(e))
                .toList()
            : null,
      );

  double get progress => totalLines > 0 ? countedLines / totalLines : 0.0;
}

class AuditLineModel {
  final int id;
  final String productName;
  final String? productBarcode;
  final String? productSku;
  final double systemQty;
  final double? actualQty;
  final double? difference;
  final String? note;
  final String? countedByName;
  final String? countedAt;

  AuditLineModel({
    required this.id,
    required this.productName,
    this.productBarcode,
    this.productSku,
    required this.systemQty,
    this.actualQty,
    this.difference,
    this.note,
    this.countedByName,
    this.countedAt,
  });

  factory AuditLineModel.fromJson(Map<String, dynamic> json) => AuditLineModel(
        id: json['id'],
        productName: json['productName'],
        productBarcode: json['productBarcode'],
        productSku: json['productSku'],
        systemQty: (json['systemQty'] as num).toDouble(),
        actualQty: (json['actualQty'] as num?)?.toDouble(),
        difference: (json['difference'] as num?)?.toDouble(),
        note: json['note'],
        countedByName: json['countedByName'],
        countedAt: json['countedAt'],
      );

  bool get isCounted => actualQty != null;
  bool get hasDiscrepancy => difference != null && difference != 0;
}
