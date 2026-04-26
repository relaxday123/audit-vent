/// Error message constants and mapper for user-friendly error display.
class ErrorMessages {
  ErrorMessages._();

  // Authentication errors
  static const String invalidEmailOrPassword =
      'Email hoặc mật khẩu không đúng.';
  static const String invalidEmailFormat = 'Email không đúng định dạng.';
  static const String accountLocked = 'Tài khoản của bạn đã bị khóa.';
  static const String sessionExpired =
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
  static const String unauthorizedAccess =
      'Bạn không có quyền thực hiện thao tác này.';
  static const String loginRequired =
      'Bạn cần đăng nhập để thực hiện thao tác này.';

  // Validation errors
  static const String requiredFieldMissing =
      'Vui lòng nhập đầy đủ các thông tin bắt buộc.';
  static const String invalidFormat = 'Định dạng dữ liệu không hợp lệ.';
  static const String fieldTooLong = 'Dữ liệu nhập vào quá dài.';
  static const String duplicateEntry = 'Dữ liệu đã tồn tại trong hệ thống.';

  // Network errors
  static const String noInternet =
      'Không có kết nối mạng. Vui lòng kiểm tra lại internet.';
  static const String serverUnreachable =
      'Không thể kết nối tới máy chủ. Vui lòng thử lại sau.';
  static const String requestTimeout =
      'Yêu cầu xử lý quá lâu. Vui lòng thử lại.';
  static const String requestCancelled = 'Yêu cầu đã bị hủy.';
  static const String badRequest =
      'Dữ liệu gửi lên không hợp lệ. Vui lòng kiểm tra lại.';
  static const String serverError =
      'Máy chủ đang gặp sự cố. Vui lòng thử lại sau.';
  static const String unknownError =
      'Đã xảy ra lỗi không xác định. Vui lòng thử lại.';

  // Business logic errors
  static const String insufficientStock =
      'Số lượng tồn kho không đủ để thực hiện giao dịch.';
  static const String invalidWarehouse = 'Kho đã chọn không hợp lệ.';
  static const String duplicateBarcode = 'Mã vạch đã tồn tại trong hệ thống.';
  static const String duplicateSku = 'SKU đã tồn tại trong hệ thống.';
  static const String duplicatePhone =
      'Số điện thoại đã tồn tại trong hệ thống.';
  static const String duplicateEmail = 'Email đã tồn tại trong hệ thống.';
  static const String invalidStatusChange =
      'Không thể thực hiện thao tác này với trạng thái hiện tại.';
  static const String invalidData =
      'Dữ liệu không hợp lệ. Vui lòng kiểm tra lại.';
  static const String resourceNotFound = 'Không tìm thấy dữ liệu yêu cầu.';

  // Success messages
  static const String savedSuccessfully = 'Đã lưu thành công.';
  static const String createdSuccessfully = 'Đã tạo thành công.';
  static const String updatedSuccessfully = 'Đã cập nhật thành công.';
  static const String deletedSuccessfully = 'Đã xóa thành công.';
  static const String loggedOutSuccessfully = 'Đã đăng xuất thành công.';

  /// Map backend error codes to user-friendly Vietnamese messages.
  static String? getErrorCodeMessage(String? errorCode) {
    switch (errorCode) {
      case 'PRODUCT_BARCODE_DUPLICATE':
        return duplicateBarcode;
      case 'PRODUCT_SKU_DUPLICATE':
        return duplicateSku;
      case 'CUSTOMER_PHONE_DUPLICATE':
        return duplicatePhone;
      case 'USER_EMAIL_DUPLICATE':
        return duplicateEmail;
      case 'ACCESS_TOKEN_EXPIRED':
      case 'INVALID_ACCESS_TOKEN':
      case 'INVALID_REFRESH_TOKEN':
      case 'REFRESH_TOKEN_EXPIRED':
      case 'REFRESH_TOKEN_REVOKED':
        return sessionExpired;
      case 'UNAUTHORIZED':
        return loginRequired;
      case 'FORBIDDEN':
        return unauthorizedAccess;
      case 'VALIDATION_ERROR':
        return requiredFieldMissing;
      case 'RESOURCE_NOT_FOUND':
        return resourceNotFound;
      case 'DATA_CONFLICT':
      case 'CONFLICT':
        return duplicateEntry;
      case 'BAD_REQUEST':
        return badRequest;
      case 'INTERNAL_SERVER_ERROR':
        return serverError;
      default:
        return null;
    }
  }

  /// Map HTTP status codes to user-friendly messages.
  static String getHttpErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return badRequest;
      case 401:
        return loginRequired;
      case 403:
        return unauthorizedAccess;
      case 404:
        return resourceNotFound;
      case 409:
        return duplicateEntry;
      case 500:
      case 502:
      case 503:
      case 504:
        return serverError;
      default:
        return unknownError;
    }
  }

  /// Map exception types to user-friendly messages.
  static String getExceptionMessage(dynamic exception) {
    final errorString = exception.toString().toLowerCase();

    if (errorString.contains('socket') || errorString.contains('connection')) {
      return noInternet;
    }

    if (errorString.contains('timeout')) {
      return requestTimeout;
    }

    if (errorString.contains('unauthorized') || errorString.contains('401')) {
      return loginRequired;
    }

    if (errorString.contains('forbidden') || errorString.contains('403')) {
      return unauthorizedAccess;
    }

    if (errorString.contains('bad request') || errorString.contains('400')) {
      return badRequest;
    }

    if (errorString.contains('server') || errorString.contains('500')) {
      return serverError;
    }

    return unknownError;
  }
}
