import 'package:dio/dio.dart';
import 'api_error.dart';
import 'error_messages.dart';

/// Centralized error handler for converting exceptions to user-friendly messages
class ErrorHandler {
  ErrorHandler._();

  /// Handle any exception and return a user-friendly error message
  static String handle(dynamic exception) {
    if (exception is String && exception.trim().isNotEmpty) {
      return exception.trim();
    }

    // Handle DioException specifically
    if (exception is DioException) {
      return _handleDioException(exception);
    }

    // Handle other exceptions
    return ErrorMessages.getExceptionMessage(exception);
  }

  /// Handle DioException with detailed error mapping
  static String _handleDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return ErrorMessages.requestTimeout;

      case DioExceptionType.badResponse:
        final statusCode = exception.response?.statusCode ?? 0;
        final apiError = ApiError.fromResponse(
          exception.response?.data,
          statusCode: statusCode,
        );
        return _mapApiError(apiError, statusCode);

      case DioExceptionType.cancel:
        return ErrorMessages.requestCancelled;

      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        // Check if it's a network error
        final message = exception.message?.toLowerCase() ?? '';
        if (message.contains('socketexception')) {
          return ErrorMessages.noInternet;
        }
        if (message.contains('connection')) {
          return ErrorMessages.serverUnreachable;
        }
        return ErrorMessages.unknownError;

      default:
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

  /// Log detailed error information (for debugging)
  static void logError(
    dynamic exception, {
    required String context,
    dynamic responseData,
  }) {
    // In a real app, this would send to a logging service (Firebase, Sentry, etc.)
    // For development, use proper logging frameworks instead of print()
    // Example: logger.d('$context: $exception');
  }
}
