import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:invenaudit/data/local/app_database.dart';
import 'package:invenaudit/data/models/product_model.dart';
import 'package:invenaudit/data/remote/api_service.dart';
import 'package:invenaudit/data/repository/product_repository.dart';
import 'package:invenaudit/features/products/presentation/product_form_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'hiển thị snackbar tiếng Việt khi backend trả duplicate barcode',
    (tester) async {
      final repository = _ThrowingProductRepository(
        DioException(
          requestOptions: RequestOptions(path: '/products'),
          response: Response(
            requestOptions: RequestOptions(path: '/products'),
            statusCode: 409,
            data: {
              'status': 409,
              'errorCode': 'PRODUCT_BARCODE_DUPLICATE',
              'message': 'Mã vạch đã tồn tại trong hệ thống.',
            },
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const ProductFormScreen(),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Sản phẩm test');
      await tester.enterText(find.byType(TextFormField).at(1), '123');
      await tester.tap(find.text('Lưu sản phẩm'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Mã vạch đã tồn tại trong hệ thống.'), findsOneWidget);
    },
  );
}

class _ThrowingProductRepository extends ProductRepository {
  _ThrowingProductRepository(this.exception)
      : super(ApiService(Dio()), AppDatabase());

  final DioException exception;

  @override
  Future<ProductModel> createProduct(Map<String, dynamic> data) async {
    throw exception;
  }
}
