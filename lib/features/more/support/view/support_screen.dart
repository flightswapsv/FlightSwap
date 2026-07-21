import 'package:flutter/material.dart';
import 'package:flight_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/figma_background.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../chat/data/models/conversation_model.dart';
import '../../../chat/data/models/message_model.dart';
import '../data/datasources/support_remote_data_source.dart';
import '../data/repositories/support_repository.dart';

class SupportScreen extends StatefulWidget {
  final String? backButtonText;

  const SupportScreen({
    super.key,
    this.backButtonText,
  });

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final SupportRepository _repository;
  late final int _currentUserId;

  bool _loading = true;
  bool _sending = false;
  String? _error;
  ConversationModel? _conversation;
  List<MessageModel> _messages = const [];

  @override
  void initState() {
    super.initState();
    final authRepo = context.read<AuthRepository>();
    _currentUserId = authRepo.currentUser?.id ?? 0;
    _repository = SupportRepository(
      SupportRemoteDataSource(
        tokenProvider: () => authRepo.token,
      ),
    );
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final conversation = await _repository.getConversation();
      final messages = await _repository.getMessages(conversation.id);

      if (!mounted) return;
      setState(() {
        _conversation = conversation;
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

    if (text.isEmpty || _sending) {
      return;
    }

    
    final conversationId = conversation?.id ?? 0;

    setState(() => _sending = true);

    try {
      final sent = await _repository.sendMessage(
        conversationId: conversationId,
        message: text,
      );
      if (!mounted) return;

      setState(() {
        _messages = [..._messages, sent];
        _controller.clear();
        _sending = false;
      });
      _scrollToEnd();

      
      if (conversation == null) {
        _load();
      }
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
    final backText = widget.backButtonText ?? 'Sgin in';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        scrolledUnderElevation: 0,
        elevation: 0,
        leadingWidth: 110,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    backText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: AppFonts.s13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.headset_mic_outlined, color: Colors.white),
            const SizedBox(width: 8),
            const Text(
              'Support',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: AppFonts.s17,
              ),
            ),
          ],
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.white.withValues(alpha: 0.2)),
        ),
      ),
      body: AdaptiveBody(
        maxWidth: 700,
        child: Column(
          children: [
            Expanded(
              child: Builder(
                builder: (context) {
                  if (_loading && _messages.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (_error != null && _messages.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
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
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              DateFormat(
                                'EEE, MMM d',
                                localeCode,
                              ).format(DateTime.now()),
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (_messages.isEmpty && !_loading)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 40),
                              child: Text(
                                context.tr('noMessagesYet'),
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5)),
                              ),
                            ),
                          )
                        else
                          ..._messages.map(
                            (message) => _MessageBubble(
                              message: message,
                              isMine: message.isMine(_currentUserId),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4B4C4F),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _controller,
                        enabled: !_sending,
                        onSubmitted: (_) => _send(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: AppFonts.s15,
                        ),
                        decoration: InputDecoration(
                          hintText: 'How are you today?',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: AppFonts.s15,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _send,
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(0xFF2D74FF),
                      child: _sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(
                                Icons.send_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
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
    final bubbleColor = isMine ? const Color(0xFF2D74FF) : const Color(0xFF2A2D34);
    final textColor = Colors.white;

    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
          bottomLeft: Radius.circular(isMine ? 12 : 4),
          bottomRight: Radius.circular(isMine ? 4 : 12),
        ),
      ),
      child: Text(
        message.message,
        style: TextStyle(
          color: textColor,
          fontSize: AppFonts.s14,
          height: 1.4,
        ),
      ),
    );

    final time = Text(
      _formatTime(message.createdAt, localeCode),
      style: const TextStyle(
        color: Colors.white70,
        fontSize: AppFonts.s11,
        fontWeight: FontWeight.w500,
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isMine) ...[
            time,
            const SizedBox(width: 8),
            Flexible(child: bubble),
          ] else ...[
            Flexible(child: bubble),
            const SizedBox(width: 8),
            time,
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime? value, String localeCode) {
    if (value == null) return '--';
    return DateFormat.jm(localeCode).format(value.toLocal());
  }
}
