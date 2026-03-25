import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../chat/data/models/conversation_model.dart';
import '../../../chat/data/models/message_model.dart';
import '../../../chat/data/repositories/chat_repository.dart';
import '../../shared/more_ui.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final ChatRepository _repository;

  bool _loading = true;
  bool _sending = false;
  String? _error;
  ConversationModel? _conversation;
  List<MessageModel> _messages = const [];

  @override
  void initState() {
    super.initState();
    _repository = ChatRepository(context.read<AuthRepository>());
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final conversations = await _repository.getConversations();
      final selected = _pickSupportConversation(conversations);

      if (selected == null) {
        if (!mounted) return;
        setState(() {
          _conversation = null;
          _messages = const [];
          _loading = false;
        });
        return;
      }

      final messages = await _repository.getMessages(selected.id);
      await _repository.markConversationRead(selected.id);

      if (!mounted) return;
      setState(() {
        _conversation = selected;
        _messages = messages;
        _loading = false;
      });
      _scrollToEnd();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _conversation = null;
        _messages = const [];
        _loading = false;
        _error = errorMessageFrom(e, fallback: 'Could not load support chat');
      });
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    final conversation = _conversation;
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
        _controller.clear();
        _sending = false;
      });
      _scrollToEnd();
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      showAppErrorSnackBar(
        context,
        errorMessageFrom(e, fallback: 'Could not send message'),
      );
    }
  }

  ConversationModel? _pickSupportConversation(
    List<ConversationModel> conversations,
  ) {
    if (conversations.isEmpty) return null;

    for (final item in conversations) {
      final name = item.displayName.toLowerCase();
      if (name.contains('support') || name.contains('admin')) {
        return item;
      }
    }

    return conversations.first;
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      appBar: AppBar(
        backgroundColor: MoreUi.bg(context),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.arrow_back_ios_new, color: MoreUi.text(context)),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Icon(Icons.support_agent, color: MoreUi.text(context)),
            const SizedBox(width: 8),
            Text(
              'Support',
              style: TextStyle(
                color: MoreUi.text(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: MoreUi.divider(context)),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: Column(
        children: [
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
                          color: MoreUi.text(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }

                if (_conversation == null) {
                  return Center(
                    child: Text(
                      'No support conversation available',
                      style: TextStyle(
                        color: MoreUi.text(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    children: [
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B78E7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            DateFormat('EEE, MMM d').format(DateTime.now()),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_messages.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Text(
                              'No messages yet',
                              style: TextStyle(color: MoreUi.muted(context)),
                            ),
                          ),
                        )
                      else
                        ..._messages.map(
                          (message) => _MessageBubble(
                            message: message,
                            isMine: message.isMine(_repository.currentUserId),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: MoreUi.isDark(context)
                          ? const Color(0xFFD8DDE7)
                          : const Color(0xFFC9CED8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: _controller,
                      enabled: !_sending && _conversation != null,
                      onSubmitted: (_) => _send(),
                      style: const TextStyle(
                        color: Color(0xFF404040),
                        fontSize: 15,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Write a message',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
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
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: const Color(0xFF3B78E7),
                    child: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_outlined, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.isMine});

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final alignment = isMine
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    final bubbleColor = isMine
        ? const Color(0xFF2C5EA9)
        : (MoreUi.isDark(context)
              ? const Color(0xFF173B77)
              : const Color(0xFF6E9BE5));
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Row(
          mainAxisAlignment: isMine
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMine)
              Container(
                constraints: const BoxConstraints(maxWidth: 240),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  message.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ),
            if (!isMine) const SizedBox(width: 8),
            Text(
              _formatTime(message.createdAt),
              style: TextStyle(
                color: MoreUi.muted(context),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (isMine) const SizedBox(width: 8),
            if (isMine)
              Container(
                constraints: const BoxConstraints(maxWidth: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  message.message,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  String _formatTime(DateTime? value) {
    if (value == null) return '--';
    return DateFormat.jm().format(value.toLocal());
  }
}
