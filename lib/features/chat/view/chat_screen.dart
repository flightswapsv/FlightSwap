import 'package:flutter/material.dart';
import 'package:flight_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/models/conversation_model.dart';
import '../data/models/message_model.dart';
import '../data/repositories/chat_repository.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../widgets/message_bubble.dart';
import '../../../core/widgets/figma_background.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.conversation});

  final ConversationModel? conversation;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final ChatRepository _repository;

  bool _loading = true;
  bool _loadingMore = false;
  bool _sending = false;
  int _page = 1;
  int _lastPage = 1;
  String? _error;
  List<MessageModel> _messages = const [];

  _ReverbConnection? _reverb;

  @override
  void initState() {
    super.initState();
    _repository = ChatRepository(context.read<AuthRepository>());
    _scrollController.addListener(_onScroll);
    _load();
    _connectWebSocket();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.offset <= 200) _loadMore();
  }

  Future<void> _load() async {
    final conversation = widget.conversation;
    if (conversation == null) {
      setState(() {
        _loading = false;
        _messages = const [];
        _error = context.tr('noConversationSelected');
      });
      return;
    }

    if (conversation.id <= 0) {
      setState(() {
        _loading = false;
        _messages = const [];
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _page = 1;
      _lastPage = 1;
      _messages = const [];
    });

    try {
      final result = await _repository.getMessages(conversation.id, page: 1);
      await _repository.markConversationRead(conversation.id);
      if (!mounted) return;
      setState(() {
        _messages = result.items;
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loading = false;
      });
      _scrollToEnd();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages = const [];
        _loading = false;
        _error = errorMessageFrom(
          e,
          fallback: context.tr('couldNotLoadMessages'),
        );
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _lastPage) return;
    final conversation = widget.conversation;
    if (conversation == null || conversation.id <= 0) return;

    setState(() => _loadingMore = true);
    try {
      final prevOffset = _scrollController.hasClients
          ? _scrollController.offset
          : 0.0;
      final prevMax = _scrollController.hasClients
          ? _scrollController.position.maxScrollExtent
          : 0.0;
      final result = await _repository.getMessages(
        conversation.id,
        page: _page + 1,
      );
      if (!mounted) return;
      setState(() {
        _messages = [...result.items, ..._messages];
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loadingMore = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        final newMax = _scrollController.position.maxScrollExtent;
        final addedHeight = newMax - prevMax;
        _scrollController.jumpTo(
          (prevOffset + addedHeight).clamp(0.0, newMax),
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    final conversation = widget.conversation;
    if (text.isEmpty || _sending || conversation == null) return;

    setState(() => _sending = true);

    try {
      final sent = await _repository.sendMessage(
        conversationId: conversation.id,
        recipientId: conversation.peerId,
        message: text,
      );
      if (!mounted) return;

      setState(() {
        _messages = [
          ..._messages,
          sent ??
              MessageModel(
                id: DateTime.now().millisecondsSinceEpoch,
                senderId: _repository.currentUserId,
                receiverId: conversation.peerId,
                message: text,
                createdAt: DateTime.now(),
              ),
        ];
        _messageController.clear();
        _sending = false;
      });
      _scrollToEnd();
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      showAppErrorSnackBar(
        context,
        errorMessageFrom(e, fallback: context.tr('couldNotSendMessage')),
      );
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _connectWebSocket() {
    if (AppConstants.reverbKey.isEmpty) return;
    final conversationId = widget.conversation?.id;
    if (conversationId == null || conversationId <= 0) return;
    final token = context.read<AuthRepository>().token;
    if (token == null) return;

    _reverb = _ReverbConnection(
      host: AppConstants.reverbHost,
      port: AppConstants.reverbPort,
      key: AppConstants.reverbKey,
      authToken: token,
      channelName: 'private-conversation.$conversationId',
      eventName: AppConstants.reverbMessageEvent,
      onMessage: (data) {
        if (!mounted) return;
        try {
          final incoming = MessageModel.fromJson(data);
          final alreadyExists = _messages.any((m) => m.id == incoming.id);
          if (!alreadyExists) {
            setState(() => _messages = [..._messages, incoming]);
            _scrollToEnd();
          }
        } catch (_) {}
      },
    );
    _reverb!.connect();
  }

  @override
  void dispose() {
    _reverb?.disconnect();
    _scrollController.removeListener(_onScroll);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeCode = Localizations.localeOf(context).languageCode;
    final titleColor = isDark ? Colors.white : AppColors.primary;
    final lineColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFD2D2D2);
    final inputBg = isDark 
        ? const Color(0xFF0F172A).withValues(alpha: 0.4) 
        : const Color(0xFFC8CDD7);
    final inputTextColor = isDark ? Colors.white : const Color(0xFF404550);
    final conversation = widget.conversation;

    return FigmaBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: titleColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF5AB1C7), Color(0xFF6490D6)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      conversation == null
                          ? context.tr('unknownUser')[0]
                          : conversation.displayName[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: AppFonts.s24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      conversation?.displayName ?? context.tr('conversation'),
                      style: TextStyle(
                        color: titleColor,
                        fontSize: AppFonts.s16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: conversation == null
                        ? null
                        : () => context.push(
                            RouteNames.chatUserProfile,
                            extra: conversation,
                          ),
                    icon: Icon(Icons.info_outline, color: titleColor, size: 30),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Divider(color: lineColor, height: 1),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (_loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (_error != null && _messages.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: titleColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }

                  if (_messages.isEmpty) {
                    return Center(
                      child: Text(
                        context.tr('noMessagesYet'),
                        style: TextStyle(
                          color: titleColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }

                  final items = _buildChatItems(_messages, localeCode);

                  return RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: items.length + (_loadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == 0 && _loadingMore) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final itemIndex = _loadingMore ? index - 1 : index;
                        final item = items[itemIndex];
                        if (item is String) {
                          return _DateSeparator(label: item);
                        }
                        final msg = item as MessageModel;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: MessageBubble(
                            text: msg.message,
                            time: _formatMessageTime(msg.createdAt, localeCode),
                            isMine: msg.isMine(_repository.currentUserId),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 18, 20),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 36,
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: TextField(
                        controller: _messageController,
                        enabled: !_sending && conversation != null,
                        onSubmitted: (_) => _send(),
                        style: TextStyle(color: inputTextColor, fontSize: AppFonts.s16),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          hintText: context.tr('writeMessage'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: _sending
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.send_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  String _formatMessageTime(DateTime? value, String localeCode) {
    if (value == null) return '--';
    return DateFormat.jm(localeCode).format(value.toLocal());
  }

  List<Object> _buildChatItems(List<MessageModel> messages, String localeCode) {
    final List<Object> items = [];
    String? lastDateLabel;
    for (final msg in messages) {
      final dateLabel = _formatDateLabel(msg.createdAt, localeCode);
      if (dateLabel != lastDateLabel) {
        items.add(dateLabel);
        lastDateLabel = dateLabel;
      }
      items.add(msg);
    }
    return items;
  }

  String _formatDateLabel(DateTime? value, String localeCode) {
    if (value == null) return '';
    final local = value.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(local.year, local.month, local.day);
    final diff = today.difference(msgDay).inDays;
    if (diff == 0) return context.tr('today');
    if (diff == 1) return context.tr('yesterday');
    return DateFormat('EEE, MMM d', localeCode).format(local);
  }
}

class _ReverbConnection {
  _ReverbConnection({
    required this.host,
    required this.port,
    required this.key,
    required this.authToken,
    required this.channelName,
    required this.eventName,
    required this.onMessage,
  });

  final String host;
  final int port;
  final String key;
  final String authToken;
  final String channelName;
  final String eventName;
  final void Function(Map<String, dynamic> data) onMessage;

  WebSocketChannel? _channel;
  StreamSubscription? _sub;

  void connect() {
    try {
      final uri = Uri.parse(
        'wss://$host:$port/app/$key?protocol=7&client=flutter&version=1.0',
      );
      _channel = WebSocketChannel.connect(uri);
      _sub = _channel!.stream.listen(_onData, onError: (_) {}, onDone: () {});
    } catch (_) {}
  }

  void _onData(dynamic raw) {
    try {
      final json = jsonDecode(raw as String) as Map<String, dynamic>;
      final event = json['event'] as String?;

      if (event == 'pusher:connection_established') {
        final connData = jsonDecode(json['data'] as String) as Map<String, dynamic>;
        final socketId = connData['socket_id'] as String?;
        if (socketId != null) _subscribe(socketId);
      } else if (event == 'pusher:ping') {
        _channel?.sink.add(jsonEncode({'event': 'pusher:pong', 'data': {}}));
      } else if (event == eventName) {
        final msgData = json['data'];
        final Map<String, dynamic> parsed = msgData is String
            ? jsonDecode(msgData) as Map<String, dynamic>
            : Map<String, dynamic>.from(msgData as Map);
        onMessage(parsed);
      }
    } catch (_) {}
  }

  Future<void> _subscribe(String socketId) async {
    try {
      final httpClient = HttpClient()..badCertificateCallback = (_, __, ___) => true;
      final request = await httpClient.postUrl(
        Uri.parse('https://$host/broadcasting/auth'),
      );
      request.headers.set('Authorization', 'Bearer $authToken');
      request.headers.set('Content-Type', 'application/x-www-form-urlencoded');
      final body = 'socket_id=${Uri.encodeComponent(socketId)}&channel_name=${Uri.encodeComponent(channelName)}';
      request.write(body);
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      httpClient.close();

      final authData = jsonDecode(responseBody) as Map<String, dynamic>;
      final auth = authData['auth'] as String;

      _channel?.sink.add(jsonEncode({
        'event': 'pusher:subscribe',
        'data': {'channel': channelName, 'auth': auth},
      }));
    } catch (_) {}
  }

  void disconnect() {
    _sub?.cancel();
    _channel?.sink.close();
  }
}

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: isDark ? Colors.white24 : Colors.black12)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: isDark ? Colors.white24 : Colors.black12)),
        ],
      ),
    );
  }
}
