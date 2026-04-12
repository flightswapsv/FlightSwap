import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../data/models/conversation_model.dart';
import '../data/repositories/chat_repository.dart';

class ChatUserProfileScreen extends StatefulWidget {
  const ChatUserProfileScreen({super.key, this.conversation});

  final ConversationModel? conversation;

  @override
  State<ChatUserProfileScreen> createState() => _ChatUserProfileScreenState();
}

class _ChatUserProfileScreenState extends State<ChatUserProfileScreen> {
  late final ChatRepository _repository;
  bool _loading = true;
  String? _error;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _repository = ChatRepository(context.read<AuthRepository>());
    _load();
  }

  Future<void> _load() async {
    final conversation = widget.conversation;
    if (conversation == null) {
      setState(() {
        _loading = false;
        _error = context.tr('noUserSelected');
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _user = conversation.peer;
    });

    if (conversation.peerId <= 0) {
      setState(() => _loading = false);
      return;
    }

    try {
      final user = await _repository.getUser(conversation.peerId);
      if (!mounted) return;
      setState(() {
        _user = user ?? conversation.peer;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = errorMessageFrom(
          e,
          fallback: context.tr('couldNotLoadUserProfile'),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.primary;
    final dividerColor = isDark
        ? const Color(0xFF363636)
        : const Color(0xFF494949);
    final user = _user ?? widget.conversation?.peer;
    final displayName = user?.fullName.isNotEmpty == true
        ? user!.fullName
        : widget.conversation?.displayName ?? context.tr('unknownUser');

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF3F3F3),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        color: textColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 82,
                            height: 82,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFF5AB1C7), Color(0xFF6490D6)],
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              displayName.isEmpty
                                  ? context.tr('unknownUser')[0]
                                  : displayName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: AppFonts.s34,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            displayName,
                            style: TextStyle(
                              color: textColor,
                              fontSize: AppFonts.s16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    _InfoRow(
                      label: context.tr('name'),
                      value: displayName,
                      textColor: textColor,
                      dividerColor: dividerColor,
                    ),
                    _InfoRow(
                      label: context.tr('phone'),
                      value: user?.phone ?? '-',
                      textColor: textColor,
                      dividerColor: dividerColor,
                    ),
                    _InfoRow(
                      label: context.tr('email'),
                      value: user?.email ?? '-',
                      textColor: textColor,
                      dividerColor: dividerColor,
                    ),
                    _InfoRow(
                      label: context.tr('base'),
                      value: user?.countryBase ?? '-',
                      textColor: textColor,
                      dividerColor: dividerColor,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _ActionButton(
                            text: context.tr('viewFlights'),
                            background: const Color(0xFF1E88FF),
                            icon: Icons.flight,
                            onTap: () => context.go(RouteNames.flight),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            text: context.tr('blockUser'),
                            background: const Color(0xFFFF3B3B),
                            icon: Icons.block,
                            onTap: () {
                              showAppErrorSnackBar(
                                context,
                                context.tr('blockUserNotAvailableYet'),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            text: context.tr('report'),
                            background: const Color(0xFFF59A2A),
                            icon: Icons.report_gmailerrorred,
                            onTap: user == null
                                ? () {}
                                : () => context.push(
                                    RouteNames.reportUser,
                                    extra: user,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.textColor,
    required this.dividerColor,
  });

  final String label;
  final String value;
  final Color textColor;
  final Color dividerColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 10, top: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: dividerColor)),
      ),
      child: Text(
        '$label : $value',
        style: TextStyle(
          color: textColor,
          fontSize: AppFonts.s15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.text,
    required this.background,
    required this.icon,
    required this.onTap,
  });

  final String text;
  final Color background;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: Icon(icon, size: 18),
        label: FittedBox(
          child: Text(
            text,
            style: const TextStyle(fontSize: AppFonts.s11, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
