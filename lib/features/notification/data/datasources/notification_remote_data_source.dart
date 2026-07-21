import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';

typedef NotificationPagedResult = ({
  List<Map<String, dynamic>> items,
  int currentPage,
  int lastPage,
});

class NotificationRemoteDataSource {
  NotificationRemoteDataSource(String? Function() tokenProvider)
      : _client = DioClient(tokenProvider: tokenProvider).dio;

  final Dio _client;

  Future<NotificationPagedResult> getNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _client.get(
      ApiEndpoints.notifications,
      queryParameters: {'page': page, 'per_page': perPage},
    );
    final items = ResponseParser.dataList(response.data);
    final pag = ResponseParser.extractPagination(response.data);
    return (items: items, currentPage: pag.$1, lastPage: pag.$2);
  }

  Future<void> markAsRead(int notificationId) async {
    await _client.put(ApiEndpoints.markNotificationRead(notificationId));
  }
}
