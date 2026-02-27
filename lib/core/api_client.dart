import 'package:dio/dio.dart';
import 'token_manager.dart';
import '../features/auth/auth_service.dart';

class ApiClient {
  static late Dio dio;

  static Future<void> init() async {
    dio = Dio(BaseOptions(
      baseUrl: "http://127.0.0.1:8000/api",
    ));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (TokenManager.accessToken != null) {
            options.headers["Authorization"] =
            "Bearer ${TokenManager.accessToken}";
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await AuthService.refreshToken();
            final request = error.requestOptions;
            request.headers["Authorization"] =
            "Bearer ${TokenManager.accessToken}";
            final cloned = await dio.fetch(request);
            return handler.resolve(cloned);
          }
          handler.next(error);
        },
      ),
    );
  }
}