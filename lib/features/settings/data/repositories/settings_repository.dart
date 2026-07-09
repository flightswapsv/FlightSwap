import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class SettingsRepository {
  SettingsRepository(this._authRepo)
      : _client = DioClient(tokenProvider: () => _authRepo.token).dio;

  final AuthRepository _authRepo;
  final Dio _client;

  Future<Map<String, dynamic>> updateNotificationSettings(Map<String, dynamic> data) async {
    final response = await _client.put(ApiEndpoints.userNotificationSettings, data: data);
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> updatePrivacySettings(Map<String, dynamic> data) async {
    final response = await _client.put(ApiEndpoints.userPrivacySettings, data: data);
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> getTripPreferences() async {
    final response = await _client.get(ApiEndpoints.userTripPreferences);
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> updateTripPreferences(Map<String, dynamic> data) async {
    final response = await _client.put(ApiEndpoints.userTripPreferences, data: data);
    return ResponseParser.asMap(response.data);
  }
}
