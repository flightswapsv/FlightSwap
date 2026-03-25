import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../data/models/conversation_model.dart';
import '../data/repositories/chat_repository.dart';
import '../widgets/chat_list_item.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final ChatRepository _repository;

  bool _loading = true;
  String? _error;
  List<ConversationModel> _items = const [];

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
      final items = await _repository.getConversations();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _loading = false;
        _error = errorMessageFrom(e, fallback: 'Could not load conversations');
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : AppColors.primary;
    final dividerColor = isDark
        ? const Color(0xFF2C2C2C)
        : const Color(0xFFD8D8D8);
    final searchBg = isDark ? const Color(0xFF161C2A) : const Color(0xFFD9DDE5);
    final hintColor = isDark
        ? const Color(0xFFAEB5C1)
        : const Color(0xFF7F8798);
    final query = _searchController.text.trim().toLowerCase();

    final items = _items.where((conversation) {
      if (query.isEmpty) return true;
      return conversation.displayName.toLowerCase().contains(query) ||
          conversation.lastMessage.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF3F3F3),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.chat),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Column(
            children: [
              Text(
                'Chat',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                height: 34,
                decoration: BoxDecoration(
                  color: searchBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primary),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF394152),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search conversations',
                    hintStyle: TextStyle(color: hintColor, fontSize: 15),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 7),
                    prefixIcon: Container(
                      margin: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.search,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    suffixIcon: IconButton(
                      onPressed: _load,
                      icon: const Icon(
                        Icons.refresh,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _load,
                  child: Builder(
                    builder: (context) {
                      if (_loading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (_error != null && _items.isEmpty) {
                        return ListView(
                          children: [
                            const SizedBox(height: 120),
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: titleColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      if (items.isEmpty) {
                        return ListView(
                          children: [
                            const SizedBox(height: 120),
                            Center(
                              child: Text(
                                'No conversations yet',
                                style: TextStyle(
                                  color: titleColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      return ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            Divider(color: dividerColor, height: 1),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return ChatListItem(
                            name: item.displayName,
                            message: item.lastMessage.isEmpty
                                ? 'No messages yet'
                                : item.lastMessage,
                            time: _formatConversationTime(item.updatedAt),
                            unreadCount: item.unreadCount,
                            avatarInitial: item.displayName[0],
                            onTap: () =>
                                context.push(RouteNames.chat, extra: item),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatConversationTime(DateTime? value) {
    if (value == null) return '--';
    return DateFormat.jm().format(value.toLocal());
  }
}
