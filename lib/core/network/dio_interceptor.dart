import 'dart:async';
import 'package:dio/dio.dart';

import '../constants/app_constants.dart';

class DioInterceptor extends Interceptor {
  DioInterceptor(this.tokenProvider);
  final String? Function() tokenProvider;

  static Future<bool> Function()? onRefreshToken;
  static bool _isRefreshing = false;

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
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      if (onRefreshToken != null && !_isRefreshing) {
        _isRefreshing = true;
        try {
          final refreshed = await onRefreshToken!();
          if (refreshed) {
            final opts = err.requestOptions;
            opts.headers['Authorization'] = 'Bearer ${tokenProvider()}';
            final retryDio = Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                headers: {'Accept': 'application/json'},
              ),
            );
            final response = await retryDio.fetch(opts);
            _isRefreshing = false;
            handler.resolve(response);
            return;
          }
        } catch (_) {}
        _isRefreshing = false;
        unauthorizedStream.add(null);
        handler.next(err);
        return;
      }
      if (!_isRefreshing) unauthorizedStream.add(null);
    }
    handler.next(err);
  }
}
