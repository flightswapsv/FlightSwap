import 'package:dio/dio.dart';
import 'dart:convert';

import '../../../../../core/network/api_endpoints.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/network/response_parser.dart';

class ReportsRemoteDataSource {
  ReportsRemoteDataSource(String? Function() tokenProvider)
    : _client = DioClient(tokenProvider: tokenProvider).dio;

  final Dio _client;

  Future<void> submitReport({
    required int reportedUserId,
    required String reason,
    String? details,
  }) async {
    await _client.post(
      ApiEndpoints.reportUser,
      data: {
        'reported_user_id': reportedUserId,
        'reason': reason,
        if (details != null && details.trim().isNotEmpty) 'details': details,
      },
    );
  }

  Future<List<Map<String, dynamic>>> getMyReports() async {
    final response = await _client.get(ApiEndpoints.myReports);
    final raw = _normalizeResponse(response.data);
    final root = ResponseParser.asMap(raw);
    final data = ResponseParser.asMap(root['data']);
    final rawItems = data['items'] ?? root['items'] ?? root['reports'];

    if (rawItems is List) {
      return rawItems
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    return const [];
  }

  dynamic _normalizeResponse(dynamic value) {
    if (value is String) {
      final text = value.trim();
      if (text.isEmpty) return const <String, dynamic>{};
      try {
        return jsonDecode(text);
      } catch (_) {
        return const <String, dynamic>{};
      }
    }
    return value;
  }
}
