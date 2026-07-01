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
    final response = await _client.dio.put(
      ApiEndpoints.userProfile,
      data: normalized,
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> updateVisibility({
    bool? profileVisible,
    bool? phoneVisible,
  }) async {
    final payload = <String, dynamic>{};
    if (profileVisible != null) payload['profile_visible'] = profileVisible;
    if (phoneVisible != null) payload['phone_visible'] = phoneVisible;

    final response = await _client.dio.put(
      ApiEndpoints.userProfile,
      data: payload,
    );
    return ResponseParser.asMap(response.data);
  }

  Future<String> deleteAccount() async {
    final response = await _client.dio.delete(ApiEndpoints.userProfile);
    final data = response.data;
    if (data is Map) {
      return data['message']?.toString() ?? '';
    }
    return '';
  }

  Future<Map<String, dynamic>> updateProfileImage(String imagePath) async {
    final response = await _client.dio.put(
      ApiEndpoints.userProfile,
      data: await _buildProfileImageFormData(imagePath),
    );
    return ResponseParser.asMap(response.data);
  }

  Map<String, dynamic> _normalizePayload(Map<String, dynamic> payload) {
    final normalized = <String, dynamic>{...payload};
    if (payload.containsKey('country_base') && !payload.containsKey('country')) {
      normalized['country'] = payload['country_base'];
    }
    if (payload.containsKey('country_base') && !payload.containsKey('base_airport')) {
      normalized['base_airport'] = payload['country_base'];
    }
    return normalized;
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
