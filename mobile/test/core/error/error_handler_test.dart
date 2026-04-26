import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invenaudit/core/error/error_handler.dart';

void main() {
  group('ErrorHandler', () {
    test('ưu tiên fieldErrors cho lỗi validation', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/products'),
        response: Response(
          requestOptions: RequestOptions(path: '/products'),
          statusCode: 400,
          data: {
            'status': 400,
            'errorCode': 'VALIDATION_ERROR',
            'message': 'Dữ liệu gửi lên không hợp lệ.',
            'fieldErrors': {
              'name': 'Tên sản phẩm là thông tin bắt buộc.',
              'baseUnit': 'Đơn vị cơ bản là thông tin bắt buộc.',
            },
          },
        ),
        type: DioExceptionType.badResponse,
      );

      expect(
        ErrorHandler.handle(exception),
        'Tên sản phẩm là thông tin bắt buộc.\nĐơn vị cơ bản là thông tin bắt buộc.',
      );
    });

    test('trả về message tiếng Việt cho duplicate barcode', () {
      final exception = DioException(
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
      );

      expect(
        ErrorHandler.handle(exception),
        'Mã vạch đã tồn tại trong hệ thống.',
      );
    });

    test('trả về message tiếng Việt cho access token hết hạn', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/products'),
        response: Response(
          requestOptions: RequestOptions(path: '/products'),
          statusCode: 401,
          data: {
            'status': 401,
            'errorCode': 'ACCESS_TOKEN_EXPIRED',
            'message': 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
          },
        ),
        type: DioExceptionType.badResponse,
      );

      expect(
        ErrorHandler.handle(exception),
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      );
    });

    test('fallback theo status code khi response không có message', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/products'),
        response: Response(
          requestOptions: RequestOptions(path: '/products'),
          statusCode: 500,
          data: {'status': 500},
        ),
        type: DioExceptionType.badResponse,
      );

      expect(
        ErrorHandler.handle(exception),
        'Máy chủ đang gặp sự cố. Vui lòng thử lại sau.',
      );
    });

    test('xử lý timeout và mất mạng', () {
      final timeoutException = DioException(
        requestOptions: RequestOptions(path: '/products'),
        type: DioExceptionType.connectionTimeout,
      );
      final networkException = DioException(
        requestOptions: RequestOptions(path: '/products'),
        type: DioExceptionType.connectionError,
        message: 'SocketException: Failed host lookup',
      );

      expect(
        ErrorHandler.handle(timeoutException),
        'Yêu cầu xử lý quá lâu. Vui lòng thử lại.',
      );
      expect(
        ErrorHandler.handle(networkException),
        'Không có kết nối mạng. Vui lòng kiểm tra lại internet.',
      );
    });
  });
}
