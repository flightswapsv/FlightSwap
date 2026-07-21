import '../../../auth/data/models/user_model.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../crew/data/crew_user.dart';
import '../datasources/chat_remote_data_source.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

typedef ConversationPage
    = ({List<ConversationModel> items, int currentPage, int lastPage});
typedef MessagePage
    = ({List<MessageModel> items, int currentPage, int lastPage});

class ChatRepository {
  ChatRepository(AuthRepository authRepository)
    : _authRepository = authRepository,
      _remote = ChatRemoteDataSource(() => authRepository.token);

  final AuthRepository _authRepository;
  final ChatRemoteDataSource _remote;

  int get currentUserId => _authRepository.currentUser?.id ?? 0;

  Future<ConversationPage> getConversations({int page = 1}) async {
    final result = await _remote.getConversations(page: page);
    final items = result.items
        .map(ConversationModel.fromJson)
        .where((c) => c.id > 0 && c.peerId != 1)
        .toList();
    return (items: items, currentPage: result.currentPage, lastPage: result.lastPage);
  }

  Future<MessagePage> getMessages(int conversationId, {int page = 1}) async {
    final result = await _remote.getMessages(conversationId, page: page);
    final items = result.items.map(MessageModel.fromJson).toList();
    return (items: items, currentPage: result.currentPage, lastPage: result.lastPage);
  }

  Future<MessageModel?> sendMessage({
    int? conversationId,
    int? recipientId,
    required String message,
    String messageType = 'text',
    int? tripId,
  }) async {
    final response = await _remote.sendMessage(
      conversationId: conversationId,
      recipientId: recipientId,
      message: message,
      messageType: messageType,
      tripId: tripId,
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

  Future<int> getUnreadCount() async {
    return _remote.getUnreadCount();
  }

  Future<List<CrewUser>> searchCrewUsers({
    String? search,
    String? status,
  }) async {
    final users = await _remote.getUsers(search: search, status: status);
    return users
        .map(CrewUser.fromJson)
        .where((item) => item.user.id > 0 && item.user.id != currentUserId)
        .toList();
  }

  Future<UserModel?> getUser(int userId) async {
    if (userId <= 0) return null;
    final response = await _remote.getUser(userId);
    final user = UserModel.fromJson(response);
    return user.id == 0 ? null : user;
  }

  Future<UserModel?> findSupportRecipient() async {
    const searches = ['support', 'admin', 'help'];

    for (final search in searches) {
      final users = await _remote.getUsers(search: search, status: 'active');
      final selected = _pickSupportUser(users);
      if (selected != null) return selected;
    }

    final users = await _remote.getUsers(status: 'active');
    return _pickSupportUser(users);
  }

  UserModel? _pickSupportUser(List<Map<String, dynamic>> items) {
    for (final item in items) {
      final user = UserModel.fromJson(item);
      if (user.id <= 0 || user.id == currentUserId) {
        continue;
      }

      final searchPool = <String>[
        user.fullName,
        user.email,
        user.status ?? '',
      ].map((value) => value.toLowerCase()).join(' ');

      if (searchPool.contains('support') ||
          searchPool.contains('admin') ||
          searchPool.contains('help')) {
        return user;
      }
    }

    return null;
  }
}
