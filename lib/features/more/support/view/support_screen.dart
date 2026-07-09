import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../auth/data/models/user_model.dart';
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
  UserModel? _supportRecipient;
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
      final convPage = await _repository.getConversations();
      final conversations = convPage.items;
      final currentConversationId = _conversation?.id;
      UserModel? supportRecipient = _supportRecipient;
      ConversationModel? selected = _pickSupportConversation(
        conversations,
        preferredConversationId: currentConversationId,
        preferredPeerId: supportRecipient?.id,
      );

      if ((selected == null || selected.id <= 0) &&
          (supportRecipient == null || supportRecipient.id <= 0)) {
        supportRecipient = await _repository.findSupportRecipient();
        selected = _pickSupportConversation(
          conversations,
          preferredConversationId: currentConversationId,
          preferredPeerId: supportRecipient?.id,
        );
      }

      if (selected == null || selected.id <= 0) {
        if (!mounted) return;
        setState(() {
          _conversation = null;
          _supportRecipient = supportRecipient;
          _loading = false;
        });
        return;
      }

      final msgPage = await _repository.getMessages(selected.id);
      try {
        await _repository.markConversationRead(selected.id);
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _conversation = selected;
        _supportRecipient = selected!.peer ?? supportRecipient;
        _messages = msgPage.items;
        _loading = false;
      });
      _scrollToEnd();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _conversation = null;
        _supportRecipient = null;
        _messages = const [];
        _loading = false;
        _error = errorMessageFrom(
          e,
          fallback: context.tr('couldNotLoadSupportChat'),
        );
      });
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    final conversation = _conversation;
    final supportRecipient = _supportRecipient;
    if (text.isEmpty || _sending) {
      return;
    }

    if ((conversation == null || conversation.id <= 0) &&
        (supportRecipient == null || supportRecipient.id <= 0)) {
      showAppErrorSnackBar(
        context,
        context.tr('noSupportConversationAvailable'),
      );
      return;
    }

    setState(() => _sending = true);

    try {
      final sent = await _repository.sendMessage(
        conversationId: conversation != null && conversation.id > 0
            ? conversation.id
            : null,
        recipientId: conversation == null || conversation.id <= 0
            ? supportRecipient?.id
            : null,
        message: text,
      );
      if (!mounted) return;

      if (conversation == null || conversation.id <= 0) {
        final optimistic = sent ??
            MessageModel(
              id: DateTime.now().millisecondsSinceEpoch,
              senderId: _repository.currentUserId,
              receiverId: supportRecipient?.id ?? 0,
              message: text,
              createdAt: DateTime.now(),
            );
        setState(() {
          _messages = [..._messages, optimistic];
          _controller.clear();
          _sending = false;
        });
        _scrollToEnd();
        await _load();
        return;
      }

      setState(() {
        _messages = [
          ..._messages,
          sent ??
              MessageModel(
                id: DateTime.now().millisecondsSinceEpoch,
                senderId: _repository.currentUserId,
                receiverId: conversation.peerId > 0
                    ? conversation.peerId
                    : (supportRecipient?.id ?? 0),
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
        errorMessageFrom(e, fallback: context.tr('couldNotSendMessage')),
      );
    }
  }

  ConversationModel? _pickSupportConversation(
    List<ConversationModel> conversations,
    {int? preferredConversationId, int? preferredPeerId}
  ) {
    if (preferredConversationId != null && preferredConversationId > 0) {
      for (final item in conversations) {
        if (item.id == preferredConversationId) {
          return item;
        }
      }
    }

    if (preferredPeerId != null && preferredPeerId > 0) {
      for (final item in conversations) {
        if (item.peerId == preferredPeerId || item.peer?.id == preferredPeerId) {
          return item;
        }
      }
    }

    for (final item in conversations) {
      if (_isSupportConversation(item)) {
        return item;
      }
    }

    return null;
  }

  bool _isSupportConversation(ConversationModel item) {
    if (item.id <= 0) return false;

    final candidates = <String>[
      item.name,
      item.displayName,
      item.peer?.fullName ?? '',
      item.peer?.email ?? '',
      item.peer?.status ?? '',
    ].map((value) => value.toLowerCase()).join(' ');

    return candidates.contains('support') ||
        candidates.contains('admin') ||
        candidates.contains('help') ||
        candidates.contains('system') ||
        candidates.contains('الدعم');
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
    final localeCode = Localizations.localeOf(context).languageCode;
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      appBar: AppBar(
        backgroundColor: MoreUi.bg(context),
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: _SupportPalette.header(context),
          ),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Icon(Icons.support_agent, color: _SupportPalette.header(context)),
            const SizedBox(width: 8),
            Text(
              context.tr('support'),
              style: TextStyle(
                color: _SupportPalette.header(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: _SupportPalette.divider(context)),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: AdaptiveBody(
        maxWidth: 700,
        child: Column(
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

                if (_conversation == null && _messages.isEmpty) {
                  return Center(
                    child: Text(
                      _supportRecipient == null
                          ? context.tr('noSupportConversationAvailable')
                          : context.tr('noMessagesYet'),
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
                            color: _SupportPalette.datePill(context),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            DateFormat(
                              'EEE, MMM d',
                              localeCode,
                            ).format(DateTime.now()),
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
                              context.tr('noMessagesYet'),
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
                    height: 38,
                    decoration: BoxDecoration(
                      color: _SupportPalette.inputBackground(context),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: _controller,
                      enabled: !_sending,
                      onSubmitted: (_) => _send(),
                      style: TextStyle(
                        color: _SupportPalette.inputText(context),
                        fontSize: AppFonts.s15,
                      ),
                      decoration: InputDecoration(
                        hintText: context.tr('writeMessage'),
                        hintStyle: TextStyle(
                          color: _SupportPalette.inputHint(context),
                          fontSize: AppFonts.s15,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        isDense: true,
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
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: _SupportPalette.sendButton(context),
                    child: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.near_me_rounded,
                            color: Colors.white,
                            size: 21,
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
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.isMine});

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final localeCode = Localizations.localeOf(context).languageCode;
    final timeColor = _SupportPalette.time(context);
    final alignment = isMine
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    final bubbleColor = _SupportPalette.bubble(context, isMine: isMine);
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
                constraints: const BoxConstraints(maxWidth: 250),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  message.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppFonts.s15,
                    height: 1.6,
                  ),
                ),
              ),
            if (!isMine) const SizedBox(width: 8),
            Text(
              _formatTime(message.createdAt, localeCode),
              style: TextStyle(
                color: timeColor,
                fontSize: AppFonts.s11,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (isMine) const SizedBox(width: 8),
            if (isMine)
              Container(
                constraints: const BoxConstraints(maxWidth: 190),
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
                  style: const TextStyle(color: Colors.white, fontSize: AppFonts.s15),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  String _formatTime(DateTime? value, String localeCode) {
    if (value == null) return '--';
    return DateFormat.jm(localeCode).format(value.toLocal());
  }
}

class _SupportPalette {
  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color header(BuildContext context) =>
      _isDark(context) ? Colors.white : AppColors.primary;

  static Color divider(BuildContext context) =>
      _isDark(context) ? const Color(0xFF334155) : const Color(0xFFDCDCDC);

  static Color datePill(BuildContext context) =>
      _isDark(context) ? const Color(0xFF58A9B7) : const Color(0xFF4A84E2);

  static Color bubble(BuildContext context, {required bool isMine}) {
    if (_isDark(context)) {
      return isMine ? const Color(0xFF58A9B7) : const Color(0xFF0F172A).withValues(alpha: 0.6);
    }
    return isMine ? const Color(0xFF6291DC) : const Color(0xFF6C99E8);
  }

  static Color time(BuildContext context) =>
      _isDark(context) ? Colors.grey : const Color(0xFF8E97A6);

  static Color inputBackground(BuildContext context) =>
      _isDark(context) ? const Color(0xFF0F172A).withValues(alpha: 0.6) : const Color(0xFFC7CDD8);

  static Color inputText(BuildContext context) => 
      _isDark(context) ? Colors.white : const Color(0xFF3E4654);

  static Color inputHint(BuildContext context) => 
      _isDark(context) ? Colors.white54 : const Color(0xFF586172);

  static Color sendButton(BuildContext context) => const Color(0xFF58A9B7);
}
