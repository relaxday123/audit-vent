import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../local/app_database.dart';
import '../models/product_model.dart';
import '../remote/api_service.dart';
import 'auth_repository.dart';

final appDatabaseProvider = Provider<AppDatabase?>((ref) {
  // Database not supported on web
  if (kIsWeb) return null;
  return AppDatabase();
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(
    ref.read(apiServiceProvider),
    ref.read(appDatabaseProvider),
  );
});

class ProductRepository {
  final ApiService _api;
  final AppDatabase? _db;

  ProductRepository(this._api, this._db);

  Future<List<ProductModel>> getProducts({bool forceRefresh = false}) async {
    // On web, always use API (no local database)
    if (kIsWeb || _db == null || forceRefresh) {
      return await _api.getProducts();
    }

    // Try local first on mobile
    final local = await _db.getAllProducts();
    if (local.isNotEmpty) {
      return local
          .map((p) => ProductModel(
                id: p.externalId,
                barcode: p.barcode,
                sku: p.sku,
                name: p.name,
                description: p.description,
                baseUnit: p.baseUnit,
                costPrice: p.costPrice,
                salePrice: p.salePrice,
                minStockQty: p.minStockQty,
                categoryName: p.categoryName,
                imageUrl: p.imageUrl,
                isActive: p.isActive,
              ))
          .toList();
    }

    try {
      final remote = await _api.getProducts();
      // Cache locally on mobile
      for (final product in remote) {
        await _db.upsertProduct(LocalProductsCompanion.insert(
          externalId: product.id,
          name: product.name,
          baseUnit: product.baseUnit,
          barcode: Value(product.barcode),
          sku: Value(product.sku),
          description: Value(product.description),
          costPrice: Value(product.costPrice),
          salePrice: Value(product.salePrice),
          minStockQty: Value(product.minStockQty),
          categoryName: Value(product.categoryName),
          imageUrl: Value(product.imageUrl),
        ));
      }
      return remote;
    } catch (_) {
      // Fallback to local cache on network error (mobile only)
      final local = await _db.getAllProducts();
      return local
          .map((p) => ProductModel(
                id: p.externalId,
                barcode: p.barcode,
                sku: p.sku,
                name: p.name,
                description: p.description,
                baseUnit: p.baseUnit,
                costPrice: p.costPrice,
                salePrice: p.salePrice,
                minStockQty: p.minStockQty,
                categoryName: p.categoryName,
                imageUrl: p.imageUrl,
                isActive: p.isActive,
              ))
          .toList();
    }
  }

  Future<ProductModel?> getProductByBarcode(String barcode) async {
    try {
      return await _api.getProductByBarcode(barcode);
    } catch (_) {
      // Try local cache on mobile only
      if (_db != null) {
        final local = await _db.getProductByBarcode(barcode);
        if (local != null) {
          return ProductModel(
            id: local.externalId,
            barcode: local.barcode,
            sku: local.sku,
            name: local.name,
            baseUnit: local.baseUnit,
            costPrice: local.costPrice,
            salePrice: local.salePrice,
            isActive: local.isActive,
          );
        }
      }
      return null;
    }
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      return await _api.getProductById(id);
    } catch (_) {
      return null;
    }
  }

  Future<ProductModel> createProduct(Map<String, dynamic> data) async {
    return await _api.createProduct(data);
  }

  Future<ProductModel> updateProduct(
      String id, Map<String, dynamic> data) async {
    return await _api.updateProduct(id, data);
  }
}
