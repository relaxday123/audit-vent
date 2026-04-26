class ApiError {
  final int? statusCode;
  final String? errorCode;
  final String? message;
  final Map<String, String> fieldErrors;

  const ApiError({
    this.statusCode,
    this.errorCode,
    this.message,
    this.fieldErrors = const {},
  });

  factory ApiError.fromResponse(dynamic responseData, {int? statusCode}) {
    if (responseData is Map<String, dynamic>) {
      return ApiError(
        statusCode: statusCode ?? _readInt(responseData['status']),
        errorCode: _readString(responseData['errorCode']),
        message: _readString(responseData['message']) ??
            _readString(responseData['error']),
        fieldErrors: _readFieldErrors(
          responseData['fieldErrors'] ?? responseData['errors'],
        ),
      );
    }

    return ApiError(statusCode: statusCode);
  }

  String? get displayMessage {
    if (fieldErrors.isNotEmpty) {
      final values = fieldErrors.values
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toSet()
          .toList();
      if (values.isNotEmpty) {
        return values.join('\n');
      }
    }

    if (message != null && message!.trim().isNotEmpty) {
      return message!.trim();
    }

    return null;
  }

  static int? _readInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String? _readString(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static Map<String, String> _readFieldErrors(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, entryValue) => MapEntry(
          key.toString(),
          entryValue?.toString() ?? '',
        ),
      );
    }
    return const {};
  }
}
