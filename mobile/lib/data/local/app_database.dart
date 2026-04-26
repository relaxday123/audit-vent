import 'package:drift/drift.dart';
import 'tables/app_tables.dart';
import 'connection/unsupported.dart'
    if (dart.library.ffi) 'connection/native.dart'
    if (dart.library.js_interop) 'connection/web.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  LocalProducts,
  LocalInventory,
  LocalTransactions,
  LocalTransactionLines,
  LocalSyncQueue,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  @override
  int get schemaVersion => 1;

  // =================== Products ===================

  Future<List<LocalProduct>> getAllProducts() => select(localProducts).get();

  Future<LocalProduct?> getProductByBarcode(String barcode) =>
      (select(localProducts)..where((t) => t.barcode.equals(barcode)))
          .getSingleOrNull();

  Future<int> upsertProduct(LocalProductsCompanion product) =>
      into(localProducts).insertOnConflictUpdate(product);

  Future<int> deleteAllProducts() => delete(localProducts).go();

  // =================== Inventory ===================

  Future<List<LocalInventoryData>> getAllInventory() =>
      select(localInventory).get();

  Future<int> upsertInventory(LocalInventoryCompanion item) =>
      into(localInventory).insertOnConflictUpdate(item);

  // =================== Transactions ===================

  Future<List<LocalTransaction>> getTransactionsByType(String type) =>
      (select(localTransactions)
            ..where((t) => t.transactionType.equals(type))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<int> insertTransaction(LocalTransactionsCompanion txn) =>
      into(localTransactions).insert(txn);

  Future<List<LocalTransactionLine>> getTransactionLines(int txnId) =>
      (select(localTransactionLines)
            ..where((t) => t.localTransactionId.equals(txnId)))
          .get();

  Future<int> insertTransactionLine(LocalTransactionLinesCompanion line) =>
      into(localTransactionLines).insert(line);

  // =================== Sync Queue ===================

  Future<List<LocalSyncQueueData>> getPendingSyncItems() =>
      (select(localSyncQueue)..where((t) => t.isSynced.equals(false))).get();

  Future<int> addToSyncQueue(LocalSyncQueueCompanion item) =>
      into(localSyncQueue).insert(item);

  Future<void> markSynced(int id) =>
      (update(localSyncQueue)..where((t) => t.id.equals(id)))
          .write(const LocalSyncQueueCompanion(isSynced: Value(true)));
}
