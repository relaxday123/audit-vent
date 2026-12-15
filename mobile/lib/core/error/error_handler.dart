import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'api_error.dart';
import 'error_messages.dart';

final _logger = Logger();

/// Centralized error handler for converting exceptions to user-friendly messages
class ErrorHandler {
  ErrorHandler._();

  /// Handle any exception and return a user-friendly error message
  static String handle(dynamic exception) {
    if (exception is String && exception.trim().isNotEmpty) {
      _logger.w('String exception: $exception');
      return exception.trim();
    }

    // Handle DioException specifically
    if (exception is DioException) {
      return _handleDioException(exception);
    }

    // Handle other exceptions
    final message = ErrorMessages.getExceptionMessage(exception);
    _logger.e('Generic exception', error: exception, stackTrace: StackTrace.current);
    return message;
  }

  /// Handle DioException with detailed error mapping
  static String _handleDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        _logger.w('Timeout error: ${exception.message}');
        return ErrorMessages.requestTimeout;

      case DioExceptionType.badResponse:
        final statusCode = exception.response?.statusCode ?? 0;
        final apiError = ApiError.fromResponse(
          exception.response?.data,
          statusCode: statusCode,
        );
        _logger.e('Bad response (HTTP $statusCode)',
            error: apiError.displayMessage ?? apiError.message,
            stackTrace: StackTrace.current);
        if (apiError.fieldErrors.isNotEmpty) {
          _logger.d('Field errors: ${apiError.fieldErrors}');
        }
        return _mapApiError(apiError, statusCode);

      case DioExceptionType.cancel:
        _logger.w('Request cancelled: ${exception.message}');
        return ErrorMessages.requestCancelled;

      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        final message = exception.message?.toLowerCase() ?? '';
        if (message.contains('socketexception')) {
          _logger.w('Socket exception: ${exception.message}');
          return ErrorMessages.noInternet;
        }
        if (message.contains('connection')) {
          _logger.w('Connection error: ${exception.message}');
          return ErrorMessages.serverUnreachable;
        }
        _logger.e('Unknown DioException', error: exception, stackTrace: StackTrace.current);
        return ErrorMessages.unknownError;

      default:
        _logger.e('Unhandled DioException type: ${exception.type}');
        return ErrorMessages.unknownError;
    }
  }

  /// Map specific API error messages to user-friendly ones
  static String _mapApiError(ApiError apiError, int statusCode) {
    final errorCodeMessage =
        ErrorMessages.getErrorCodeMessage(apiError.errorCode);
    final displayMessage = apiError.displayMessage;

    if (apiError.fieldErrors.isNotEmpty && displayMessage != null) {
      return displayMessage;
    }

    final businessMessage = _mapBusinessMessage(displayMessage);
    if (businessMessage != null) {
      return businessMessage;
    }

    if (errorCodeMessage != null) {
      if (apiError.errorCode == 'VALIDATION_ERROR' &&
          displayMessage != null &&
          displayMessage.isNotEmpty) {
        return displayMessage;
      }
      return errorCodeMessage;
    }

    if (displayMessage != null && displayMessage.isNotEmpty) {
      return displayMessage;
    }

    return ErrorMessages.getHttpErrorMessage(statusCode);
  }

  static String? _mapBusinessMessage(String? message) {
    if (message == null || message.trim().isEmpty) {
      return null;
    }

    final normalized = message.trim();
    final lower = normalized.toLowerCase();
    final productName = _quotedValue(normalized);

    if (lower.startsWith('no stock for product')) {
      return productName == null
          ? 'Sản phẩm chưa có tồn kho. Vui lòng nhập kho trước khi bán.'
          : 'Sản phẩm "$productName" chưa có tồn kho. Vui lòng nhập kho trước khi bán.';
    }

    if (lower.startsWith('insufficient stock for product')) {
      return productName == null
          ? 'Số lượng tồn kho không đủ. Vui lòng kiểm tra lại giỏ hàng hoặc nhập thêm hàng.'
          : 'Sản phẩm "$productName" không đủ tồn kho. Vui lòng giảm số lượng hoặc nhập thêm hàng.';
    }

    if (lower.startsWith('missing price tier')) {
      return productName == null
          ? 'Sản phẩm chưa được cấu hình giá bán. Vui lòng cập nhật giá sản phẩm trước khi bán.'
          : 'Sản phẩm "$productName" chưa được cấu hình giá bán. Vui lòng cập nhật giá trước khi bán.';
    }

    if (lower.startsWith('invalid price tier')) {
      return productName == null
          ? 'Bậc giá bán không hợp lệ. Vui lòng chọn lại bậc giá.'
          : 'Bậc giá bán của sản phẩm "$productName" không hợp lệ. Vui lòng chọn lại bậc giá.';
    }

    if (lower.startsWith('order exceeds customer debt limit')) {
      return 'Đơn hàng vượt hạn mức công nợ của khách hàng. Vui lòng thu bớt nợ hoặc chọn phương thức thanh toán khác.';
    }

    if (lower.startsWith('customer is required for unpaid') ||
        lower.startsWith('customer is required for partially paid')) {
      return 'Vui lòng chọn khách hàng khi tạo đơn chưa thanh toán hoặc thanh toán một phần.';
    }

    return null;
  }

  static String? _quotedValue(String message) {
    final singleQuoteMatch = RegExp(r"'([^']+)'").firstMatch(message);
    if (singleQuoteMatch != null) {
      return singleQuoteMatch.group(1);
    }

    final forProductMatch = RegExp(r'for product\s+(.+)', caseSensitive: false)
        .firstMatch(message);
    return forProductMatch?.group(1)?.trim();
  }
}
