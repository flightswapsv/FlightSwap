import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource({required String? Function() tokenProvider})
    : _client = DioClient(tokenProvider: tokenProvider);

  final DioClient _client;

  Future<Map<String, dynamic>> getCurrentProfile() async {
    final response = await _client.dio.get(ApiEndpoints.userProfile);
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> payload,
  ) async {
    final normalized = _normalizePayload(payload);

    try {
      if (_usesModernUserEndpoint(payload)) {
        final response = await _client.dio.put(
          ApiEndpoints.userProfile,
          data: normalized,
        );
        return ResponseParser.asMap(response.data);
      }

      final response = await _client.dio.post(
        ApiEndpoints.updateProfile,
        data: normalized,
      );
      return ResponseParser.asMap(response.data);
    } on DioException catch (error) {
      if (!_shouldFallback(error)) rethrow;

      final response = await _client.dio.put(
        ApiEndpoints.userProfile,
        data: normalized,
      );
      return ResponseParser.asMap(response.data);
    }
  }

  Future<Map<String, dynamic>> updateVisibility({
    bool? profileVisible,
    bool? phoneVisible,
  }) async {
    final payload = <String, dynamic>{};
    if (profileVisible != null) payload['profile_visible'] = profileVisible;
    if (phoneVisible != null) payload['phone_visible'] = phoneVisible;

    try {
      final response = await _client.dio.post(
        ApiEndpoints.updateProfile,
        data: payload,
      );
      return ResponseParser.asMap(response.data);
    } on DioException catch (error) {
      if (!_shouldFallback(error)) rethrow;

      final response = await _client.dio.put(
        ApiEndpoints.userProfile,
        data: payload,
      );
      return ResponseParser.asMap(response.data);
    }
  }

  Future<Map<String, dynamic>> updateProfileImage(String imagePath) async {
    try {
      final response = await _client.dio.put(
        ApiEndpoints.userProfile,
        data: await _buildProfileImageFormData(imagePath),
      );
      return ResponseParser.asMap(response.data);
    } on DioException catch (error) {
      if (!_shouldImageFallback(error)) rethrow;

      final response = await _client.dio.post(
        ApiEndpoints.updateProfile,
        data: await _buildProfileImageFormData(imagePath),
      );
      return ResponseParser.asMap(response.data);
    }
  }

  Map<String, dynamic> _normalizePayload(Map<String, dynamic> payload) {
    final normalized = <String, dynamic>{...payload};
    if (payload.containsKey('country_base') &&
        !payload.containsKey('country')) {
      normalized['country'] = payload['country_base'];
    }
    if (payload.containsKey('country_base') &&
        !payload.containsKey('base_airport')) {
      normalized['base_airport'] = payload['country_base'];
    }
    return normalized;
  }

  bool _usesModernUserEndpoint(Map<String, dynamic> payload) {
    const supported = {'full_name', 'phone', 'country', 'country_base'};
    return payload.keys.every(supported.contains);
  }

  bool _shouldFallback(DioException error) {
    final statusCode = error.response?.statusCode;
    return statusCode == 404 || statusCode == 405;
  }

  bool _shouldImageFallback(DioException error) {
    final statusCode = error.response?.statusCode;
    return statusCode == 404 ||
        statusCode == 405 ||
        statusCode == 415 ||
        statusCode == 422;
  }

  Future<FormData> _buildProfileImageFormData(String imagePath) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final fileName = imagePath.split('/').last;

    return FormData.fromMap({
      'profile_image': MultipartFile.fromBytes(bytes, filename: fileName),
      'avatar': MultipartFile.fromBytes(bytes, filename: fileName),
      'image': MultipartFile.fromBytes(bytes, filename: fileName),
      'photo': MultipartFile.fromBytes(bytes, filename: fileName),
    });
  }
}
