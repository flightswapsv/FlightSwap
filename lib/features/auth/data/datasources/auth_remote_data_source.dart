import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';
import '../models/registration_options_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({String? Function()? tokenProvider})
    : _client = DioClient(tokenProvider: tokenProvider ?? (() => null)).dio;

  final Dio _client;

  Future<RegistrationOptionsData> getRegistrationOptions({
    int? airlineId,
  }) async {
    final response = await _client.get(
      ApiEndpoints.registrationOptions,
      queryParameters: airlineId == null ? null : {'airline_id': airlineId},
    );

    return RegistrationOptionsData.fromJson(
      ResponseParser.asMap(response.data),
    );
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );

    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> payload) async {
    final response = await _client.post(ApiEndpoints.register, data: payload);

    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> verifyOtp({
    required int userId,
    required String otp,
  }) async {
    final response = await _client.post(
      ApiEndpoints.verifyOtp,
      data: {'user_id': userId, 'otp': otp},
    );

    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> resendOtp({required int userId}) async {
    final response = await _client.post(
      ApiEndpoints.resendOtp,
      data: {'user_id': userId},
    );

    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> getCurrentUser(String token) async {
    final client = DioClient(tokenProvider: () => token).dio;
    final response = await client.get(ApiEndpoints.userProfile);
    return ResponseParser.asMap(response.data);
  }

  Future<void> logout(String token) async {
    final client = DioClient(tokenProvider: () => token).dio;
    await client.post(ApiEndpoints.logout);
  }

  // Password Reset
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await _client.post(
      ApiEndpoints.passwordForgot,
      data: {'email': email},
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> validateResetToken(String email, String token) async {
    final response = await _client.get(
      ApiEndpoints.passwordValidateToken,
      queryParameters: {'email': email, 'token': token},
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _client.post(
      ApiEndpoints.passwordReset,
      data: {
        'email': email,
        'token': token,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final response = await _client.post(
      ApiEndpoints.passwordChange,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      },
    );
    return ResponseParser.asMap(response.data);
  }

  // Biometric
  Future<Map<String, dynamic>> setupBiometricCode({
    required String code,
    required String codeConfirmation,
  }) async {
    final response = await _client.post(
      ApiEndpoints.biometricSetupCode,
      data: {'code': code, 'code_confirmation': codeConfirmation},
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> loginWithBiometricCode({
    required String email,
    required String code,
  }) async {
    final response = await _client.post(
      ApiEndpoints.biometricLoginCode,
      data: {'email': email, 'code': code},
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> setupFaceId({
    required String publicKey,
    required String deviceId,
  }) async {
    final response = await _client.post(
      ApiEndpoints.biometricSetupFaceId,
      data: {'public_key': publicKey, 'device_id': deviceId},
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> loginWithFaceId({
    required String email,
    required String deviceId,
    required String signature,
  }) async {
    final response = await _client.post(
      ApiEndpoints.biometricLoginFaceId,
      data: {
        'email': email,
        'device_id': deviceId,
        'signature': signature,
      },
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> getBiometricStatus() async {
    final response = await _client.get(ApiEndpoints.biometricStatus);
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> disableBiometric() async {
    final response = await _client.delete(ApiEndpoints.biometricDisable);
    return ResponseParser.asMap(response.data);
  }
}
