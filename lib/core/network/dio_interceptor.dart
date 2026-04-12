import 'dart:async';
import 'package:dio/dio.dart';

class DioInterceptor extends Interceptor {
  DioInterceptor(this.tokenProvider);
  final String? Function() tokenProvider;

  static final StreamController<void> unauthorizedStream =
      StreamController<void>.broadcast();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = tokenProvider();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Accept'] = 'application/json';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      unauthorizedStream.add(null);
    }
    handler.next(err);
  }
}
