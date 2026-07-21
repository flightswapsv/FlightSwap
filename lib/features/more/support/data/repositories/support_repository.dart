import '../../../../chat/data/models/conversation_model.dart';
import '../../../../chat/data/models/message_model.dart';
import '../datasources/support_remote_data_source.dart';

class SupportRepository {
  const SupportRepository(this._remote);

  final SupportRemoteDataSource _remote;

  Future<ConversationModel> getConversation() async {
    final res = await _remote.getConversation();
    if (res['data'] != null) {
      return ConversationModel.fromJson(res['data']);
    }
    throw Exception(res['message'] ?? 'Failed to load support conversation');
  }

  Future<List<MessageModel>> getMessages(int conversationId, {int page = 1}) async {
    final res = await _remote.getMessages(conversationId, page: page);
    if (res['data']?['data'] is List) {
      final list = res['data']['data'] as List;
      return list.map((e) => MessageModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<MessageModel> sendMessage({
    required int conversationId,
    required String message,
  }) async {
    final res = await _remote.sendMessage(
      conversationId: conversationId,
      message: message,
    );
    if (res['data'] != null) {
      return MessageModel.fromJson(res['data']);
    }
    throw Exception(res['message'] ?? 'Failed to send message');
  }

  /// Badge count: prefer unread, otherwise total messages inside support chat.
  Future<int> getBadgeCount() async {
    try {
      final conversation = await getConversation();
      if (conversation.unreadCount > 0) {
        return conversation.unreadCount;
      }
      final messages = await getMessages(conversation.id);
      return messages.length;
    } catch (_) {
      return 0;
    }
  }
}
