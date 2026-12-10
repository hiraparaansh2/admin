import 'package:dio/dio.dart';

/// Turns any API error into a short message for the admin.
String apiErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['error'] is String) {
      final fields = data['fields'];
      if (fields is Map && fields.isNotEmpty) return '${data['error']}: ${fields.values.join(', ')}';
      return data['error'] as String;
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'The server took too long to respond. Please try again.';
      case DioExceptionType.connectionError:
        return 'Cannot reach the server. Is the backend running?';
      default:
        break;
    }
    final code = error.response?.statusCode;
    if (code == 401) return 'Your session has expired. Please log in again.';
    if (code == 403) return 'Admin access required.';
    if (code != null && code >= 500) return 'Server error. Please try again later.';
  }
  return 'Something went wrong. Please try again.';
}

int? apiErrorStatus(Object error) => error is DioException ? error.response?.statusCode : null;
