import 'package:dio/dio.dart';

import '../../../../../core/network/api_endpoints.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/network/response_parser.dart';

class SupportRemoteDataSource {
  SupportRemoteDataSource({String? Function()? tokenProvider})
    : _client = DioClient(tokenProvider: tokenProvider ?? (() => null)).dio;

  final Dio _client;

  Future<Map<String, dynamic>> getConversation() async {
    final response = await _client.get(ApiEndpoints.supportConversation);
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> getMessages(int conversationId, {int page = 1, int perPage = 50}) async {
    final response = await _client.get(
      ApiEndpoints.supportMessages(conversationId),
      queryParameters: {'page': page, 'per_page': perPage},
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> sendMessage({
    required int conversationId,
    required String message,
    String messageType = 'text',
  }) async {
    final response = await _client.post(
      ApiEndpoints.supportSendMessage,
      data: {
        'conversation_id': conversationId,
        'message': message,
        'message_type': messageType,
      },
    );
    return ResponseParser.asMap(response.data);
  }
}
