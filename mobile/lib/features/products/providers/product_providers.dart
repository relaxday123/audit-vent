import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repository/product_repository.dart';

final productListProvider =
    FutureProvider.autoDispose<List<ProductModel>>((ref) async {
  final repo = ref.read(productRepositoryProvider);
  return repo.getProducts();
});

final productByIdProvider =
    FutureProvider.autoDispose.family<ProductModel?, String>((ref, id) async {
  final repo = ref.read(productRepositoryProvider);
  return repo.getProductById(id);
});
