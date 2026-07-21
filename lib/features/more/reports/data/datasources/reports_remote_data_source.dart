import 'package:dio/dio.dart';
import 'dart:convert';

import '../../../../../core/network/api_endpoints.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/network/response_parser.dart';

typedef PagedReports = ({
  List<Map<String, dynamic>> items,
  int currentPage,
  int lastPage,
  int total,
});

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

  Future<PagedReports> getMyReports({int page = 1}) async {
    final response = await _client.get(
      ApiEndpoints.myReports,
      queryParameters: {'page': page},
    );
    final raw = _normalizeResponse(response.data);
    final root = ResponseParser.asMap(raw);
    final data = ResponseParser.asMap(root['data']);
    final rawItems = data['items'] ?? root['items'] ?? root['reports'];

    List<Map<String, dynamic>> items = const [];
    if (rawItems is List) {
      items = rawItems
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    final pag = ResponseParser.extractPagination(raw);
    final total = ResponseParser.extractTotal(raw, fallback: items.length);
    return (
      items: items,
      currentPage: pag.$1,
      lastPage: pag.$2,
      total: total,
    );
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
