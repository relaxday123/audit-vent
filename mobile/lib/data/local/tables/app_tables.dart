import 'package:drift/drift.dart';

// =================== Local Tables ===================

class LocalProducts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get externalId => text()();
  TextColumn get barcode => text().nullable()();
  TextColumn get sku => text().nullable()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get baseUnit => text()();
  RealColumn get costPrice => real().nullable()();
  RealColumn get salePrice => real().nullable()();
  RealColumn get minStockQty => real().nullable()();
  TextColumn get categoryName => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
}

class LocalInventory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get productName => text()();
  TextColumn get productBarcode => text().nullable()();
  TextColumn get warehouseName => text()();
  TextColumn get locationCode => text().nullable()();
  RealColumn get quantity => real()();
  TextColumn get unit => text()();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
}

class LocalTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get externalId => text().nullable()();
  TextColumn get transactionType => text()();
  TextColumn get status => text().withDefault(const Constant('DRAFT'))();
  IntColumn get warehouseId => integer()();
  TextColumn get warehouseName => text()();
  IntColumn get supplierId => integer().nullable()();
  TextColumn get referenceNo => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get transactionDate => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class LocalTransactionLines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get localTransactionId =>
      integer().references(LocalTransactions, #id)();
  IntColumn get productId => integer()();
  TextColumn get productName => text()();
  TextColumn get productBarcode => text().nullable()();
  RealColumn get quantity => real()();
  TextColumn get unit => text()();
  RealColumn get unitCost => real().nullable()();
  RealColumn get totalCost => real().nullable()();
  TextColumn get locationCode => text().nullable()();
  TextColumn get note => text().nullable()();
}

class LocalSyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get action => text()();
  TextColumn get entityType => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
}
