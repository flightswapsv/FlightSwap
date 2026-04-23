import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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

  @override
  void initState() {
    super.initState();
    _repository = ChatRepository(context.read<AuthRepository>());
    _scrollController.addListener(_onScroll);
    _load();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    // Scroll to top → load older messages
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
      final result = await _repository.getMessages(
        conversation.id,
        page: _page + 1,
      );
      if (!mounted) return;
      final oldLength = _messages.length;
      setState(() {
        _messages = [...result.items, ..._messages];
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loadingMore = false;
      });
      // Keep scroll position stable after prepend
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        final newMax = _scrollController.position.maxScrollExtent;
        final addedHeight = newMax - _scrollController.position.maxScrollExtent;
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

  @override
  void dispose() {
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
        ? const Color(0xFF303030)
        : const Color(0xFFD2D2D2);
    final inputBg = isDark ? const Color(0xFFD6DAE2) : const Color(0xFFC8CDD7);
    final inputTextColor = const Color(0xFF404550);
    final conversation = widget.conversation;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF3F3F3),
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                DateFormat('EEE, MMM d', localeCode).format(DateTime.now()),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 20),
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

                  return RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _messages.length + (_loadingMore ? 1 : 0),
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        if (index == 0 && _loadingMore) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final msgIndex = _loadingMore ? index - 1 : index;
                        final item = _messages[msgIndex];
                        return MessageBubble(
                          text: item.message,
                          time: _formatMessageTime(item.createdAt, localeCode),
                          isMine: item.isMine(_repository.currentUserId),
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
    );
  }

  String _formatMessageTime(DateTime? value, String localeCode) {
    if (value == null) return '--';
    return DateFormat.jm(localeCode).format(value.toLocal());
  }
}
