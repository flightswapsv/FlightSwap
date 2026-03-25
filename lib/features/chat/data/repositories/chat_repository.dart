import '../../../auth/data/models/user_model.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class ChatRepository {
  ChatRepository(AuthRepository authRepository)
    : _authRepository = authRepository,
      _remote = ChatRemoteDataSource(() => authRepository.token);

  final AuthRepository _authRepository;
  final ChatRemoteDataSource _remote;

  int get currentUserId => _authRepository.currentUser?.id ?? 0;

  Future<List<ConversationModel>> getConversations() async {
    final items = await _remote.getConversations();
    return items.map(ConversationModel.fromJson).toList();
  }

  Future<List<MessageModel>> getMessages(int conversationId) async {
    final items = await _remote.getMessages(conversationId);
    return items.map(MessageModel.fromJson).toList();
  }

  Future<MessageModel?> sendMessage({
    int? conversationId,
    int? recipientId,
    required String message,
  }) async {
    final response = await _remote.sendMessage(
      conversationId: conversationId,
      recipientId: recipientId,
      message: message,
    );

    final data = response['data'];
    if (data is Map) {
      return MessageModel.fromJson(Map<String, dynamic>.from(data));
    }

    return null;
  }

  Future<void> markConversationRead(int conversationId) {
    return _remote.markConversationRead(conversationId);
  }

  Future<void> reportUser({
    required int reportedUserId,
    required String reason,
    String? details,
  }) async {
    await _remote.reportUser(
      reportedUserId: reportedUserId,
      reason: reason,
      details: details,
    );
  }

  Future<UserModel?> getUser(int userId) async {
    if (userId <= 0) return null;
    final response = await _remote.getUser(userId);
    final user = UserModel.fromJson(response);
    return user.id == 0 ? null : user;
  }
}
