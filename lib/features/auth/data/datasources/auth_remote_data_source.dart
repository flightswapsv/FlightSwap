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
}
