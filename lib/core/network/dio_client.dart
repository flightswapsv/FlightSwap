import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import 'dio_interceptor.dart';

class DioClient {
  DioClient({required String? Function() tokenProvider})
    : dio = Dio(
        BaseOptions(
          baseUrl: AppConstants.baseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
          headers: const {'Content-Type': 'application/json'},
        ),
      )..interceptors.add(DioInterceptor(tokenProvider));

  final Dio dio;
}
