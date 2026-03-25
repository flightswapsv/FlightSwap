import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

String errorMessageFrom(
  dynamic error, {
  String fallback = 'Something went wrong',
}) {
  if (error is ApiException) {
    return error.message;
  }

  if (error is DioException) {
    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final message = data['message'] ?? data['error'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
    }

    if (error.message != null && error.message!.trim().isNotEmpty) {
      return error.message!;
    }
  }

  final text = error?.toString() ?? fallback;
  return text.trim().isEmpty ? fallback : text;
}
