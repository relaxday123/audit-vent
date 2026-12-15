import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/app_database.dart';
import '../../data/remote/api_service.dart';
import '../../data/repository/auth_repository.dart';
import '../../data/repository/product_repository.dart';

final syncManagerProvider = Provider<SyncManager?>((ref) {
  final db = ref.read(appDatabaseProvider);
  // Sync manager not available on web (no local database)
  if (db == null) return null;
  return SyncManager(
    db,
    ref.read(apiServiceProvider),
  );
});

class SyncManager {
  final AppDatabase _db;
  final ApiService _api;
  Timer? _syncTimer;
  StreamSubscription? _connectivitySubscription;

  SyncManager(this._db, this._api);

  void start() {
    _syncTimer = Timer.periodic(const Duration(seconds: 30), (_) => sync());
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((results) {
      final hasConnection = results.any((r) => r != ConnectivityResult.none);
      if (hasConnection) sync();
    });
  }

  void stop() {
    _syncTimer?.cancel();
    _connectivitySubscription?.cancel();
  }

  Future<void> sync() async {
    try {
      final pending = await _db.getPendingSyncItems();
      for (final item in pending) {
        try {
          final payload = _parsePayload(item.payload);
          switch (item.entityType) {
            case 'stock_transaction':
              if (item.action == 'STOCK_IN') {
                await _api.createStockIn(payload);
              } else if (item.action == 'STOCK_OUT') {
                await _api.createStockOut(payload);
              }
              break;
          }
          await _db.markSynced(item.id);
        } catch (_) {
          // Will retry on next sync cycle
        }
      }
      await _refreshProducts();
    } catch (_) {
      // Sync failed, will retry
    }
  }

  Future<void> _refreshProducts() async {
    try {
      final products = await _api.getProducts();
      await _db.deleteAllProducts();
      for (final p in products) {
        await _db.upsertProduct(LocalProductsCompanion.insert(
          externalId: p.id,
          name: p.name,
          baseUnit: p.baseUnit,
        ));
      }
    } catch (_) {
      // Products refresh failed — will retry
    }
  }

  /// P0-MOB-04: Parse the JSON payload string from the local sync queue.
  Map<String, dynamic> _parsePayload(String payload) {
    if (payload.isEmpty) return {};
    try {
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }
}
