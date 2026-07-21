import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';

typedef ChatPagedResult
    = ({List<Map<String, dynamic>> items, int currentPage, int lastPage});

class ChatRemoteDataSource {
  ChatRemoteDataSource(String? Function() tokenProvider)
    : _client = DioClient(tokenProvider: tokenProvider).dio;

  final Dio _client;

  Future<ChatPagedResult> getConversations({int page = 1}) async {
    final response = await _getWithFallback(
      primary: ApiEndpoints.chatConversations,
      fallback: ApiEndpoints.conversations,
      page: page,
    );
    final items = ResponseParser.dataList(response.data);
    final pag = ResponseParser.extractPagination(response.data);
    return (items: items, currentPage: pag.$1, lastPage: pag.$2);
  }

  Future<ChatPagedResult> getMessages(int conversationId, {int page = 1}) async {
    final response = await _getWithFallback(
      primary: ApiEndpoints.chatMessages(conversationId),
      fallback: ApiEndpoints.messages(conversationId),
      page: page,
    );
    final items = ResponseParser.dataList(response.data);
    final pag = ResponseParser.extractPagination(response.data);
    return (items: items, currentPage: pag.$1, lastPage: pag.$2);
  }

  Future<Map<String, dynamic>> sendMessage({
    int? conversationId,
    int? recipientId,
    required String message,
    String messageType = 'text',
    int? tripId,
  }) async {
    final payload = <String, dynamic>{
      if (conversationId != null && conversationId > 0)
        'conversation_id': conversationId,
      if (recipientId != null && recipientId > 0) ...{
        'receiver_id': recipientId,
        'recipient_id': recipientId,
      },
      'message': message,
      'message_type': messageType,
      if (tripId != null && tripId > 0) 'trip_id': tripId,
    };

    final response = await _postWithFallback(
      primary: ApiEndpoints.chatSend,
      fallback: ApiEndpoints.sendMessage,
      data: payload,
    );
    return ResponseParser.asMap(response.data);
  }

  Future<void> markConversationRead(int conversationId) async {
    try {
      await _client.post(
        ApiEndpoints.chatMarkRead,
        data: {'conversation_id': conversationId},
      );
    } on DioException catch (error) {
      if (!_shouldFallback(error)) rethrow;
      await _client.post(ApiEndpoints.markMessagesRead(conversationId));
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await _client.get(ApiEndpoints.chatUnreadCount);
      final data = ResponseParser.asMap(response.data);
      final nested = data['data'];
      if (nested is Map) {
        final count = nested['unread_count'] ?? nested['count'] ?? nested['total'];
        return _toInt(count);
      }
      return _toInt(data['unread_count'] ?? data['count'] ?? 0);
    } catch (_) {
      return 0;
    }
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Future<Map<String, dynamic>> getUser(int userId) async {
    final response = await _client.get(ApiEndpoints.userDetails(userId));
    return ResponseParser.asMap(response.data);
  }

  Future<List<Map<String, dynamic>>> getUsers({
    String? search,
    String? status,
  }) async {
    final response = await _client.get(
      ApiEndpoints.users,
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
      },
    );
    return ResponseParser.dataList(response.data);
  }

  Future<Response<dynamic>> _getWithFallback({
    required String primary,
    required String fallback,
    int page = 1,
  }) async {
    final params = {'page': page};
    try {
      return await _client.get(primary, queryParameters: params);
    } on DioException catch (error) {
      if (!_shouldFallback(error)) rethrow;
      return _client.get(fallback, queryParameters: params);
    }
  }

  Future<Response<dynamic>> _postWithFallback({
    required String primary,
    required String fallback,
    required Map<String, dynamic> data,
  }) async {
    try {
      return await _client.post(primary, data: data);
    } on DioException catch (error) {
      if (!_shouldFallback(error)) rethrow;
      final legacyData = <String, dynamic>{...data};
      legacyData.remove('message_type');
      return _client.post(fallback, data: legacyData);
    }
  }

  bool _shouldFallback(DioException error) {
    final statusCode = error.response?.statusCode;
    return statusCode == 404 || statusCode == 405;
  }
}
