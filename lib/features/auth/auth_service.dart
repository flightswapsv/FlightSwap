import '../../core/api_client.dart';
import '../../core/token_manager.dart';
import '../../core/secure_storage_service.dart';

class AuthService {
  static Future<void> login(String email, String password) async {
    final response = await ApiClient.dio.post("/login", data: {
      "email": email,
      "password": password,
    });

    // TokenManager.setAccessToken(response.data["access_token"]);

    // await SecureStorageService.saveRefreshToken(
    //     response.data["refresh_token"]);
  }

  static Future<void> refreshToken() async {
    final refresh = await SecureStorageService.getRefreshToken();

    final response =
    await ApiClient.dio.post("/refresh", data: {
      "refresh_token": refresh,
    });

    TokenManager.setAccessToken(response.data["access_token"]);
  }

  static Future<void> logout() async {
    TokenManager.clear();
    await SecureStorageService.clear();
  }
}