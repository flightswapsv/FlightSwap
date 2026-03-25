import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';

class ChatRemoteDataSource {
  ChatRemoteDataSource(String? Function() tokenProvider)
    : _client = DioClient(tokenProvider: tokenProvider).dio;

  final Dio _client;

  Future<List<Map<String, dynamic>>> getConversations() async {
    final response = await _getWithFallback(
      primary: ApiEndpoints.chatConversations,
      fallback: ApiEndpoints.conversations,
    );
    return ResponseParser.dataList(response.data);
  }

  Future<List<Map<String, dynamic>>> getMessages(int conversationId) async {
    final response = await _getWithFallback(
      primary: ApiEndpoints.chatMessages(conversationId),
      fallback: ApiEndpoints.messages(conversationId),
    );
    return ResponseParser.dataList(response.data);
  }

  Future<Map<String, dynamic>> sendMessage({
    int? conversationId,
    int? recipientId,
    required String message,
  }) async {
    final payload = <String, dynamic>{
      if (conversationId != null && conversationId > 0)
        'conversation_id': conversationId,
      if (recipientId != null && recipientId > 0) 'recipient_id': recipientId,
      'message': message,
      'message_type': 'text',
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

  Future<Map<String, dynamic>> reportUser({
    required int reportedUserId,
    required String reason,
    String? details,
  }) async {
    final response = await _client.post(
      ApiEndpoints.reportUser,
      data: {
        'reported_user_id': reportedUserId,
        'reason': reason,
        if (details != null && details.trim().isNotEmpty) 'details': details,
      },
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> getUser(int userId) async {
    final response = await _client.get(ApiEndpoints.userDetails(userId));
    return ResponseParser.asMap(response.data);
  }

  Future<Response<dynamic>> _getWithFallback({
    required String primary,
    required String fallback,
  }) async {
    try {
      return await _client.get(primary);
    } on DioException catch (error) {
      if (!_shouldFallback(error)) rethrow;
      return _client.get(fallback);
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
