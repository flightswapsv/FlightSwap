import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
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
  final ScrollController _scrollController = ScrollController();
  late final ChatRepository _repository;

  bool _loading = true;
  bool _loadingMore = false;
  int _page = 1;
  int _lastPage = 1;
  String? _error;
  List<ConversationModel> _items = const [];

  @override
  void initState() {
    super.initState();
    _repository = ChatRepository(context.read<AuthRepository>());
    _scrollController.addListener(_onScroll);
    _load();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    if (_scrollController.offset >= max - 200) _loadMore();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _page = 1;
      _lastPage = 1;
      _items = const [];
    });

    try {
      final result = await _repository.getConversations(page: 1);
      if (!mounted) return;
      setState(() {
        _items = result.items;
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _loading = false;
        _error = errorMessageFrom(
          e,
          fallback: context.tr('couldNotLoadConversations'),
        );
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _lastPage) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _repository.getConversations(page: _page + 1);
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...result.items];
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeCode = Localizations.localeOf(context).languageCode;
    final titleColor = isDark ? Colors.white : AppColors.primary;
    final dividerColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFD8D8D8);
    final searchBg = isDark 
        ? const Color(0xFF0F172A).withValues(alpha: 0.4) 
        : const Color(0xFFD9DDE5);
    final hintColor = isDark
        ? const Color(0xFF64748B)
        : const Color(0xFF7F8798);
    final query = _searchController.text.trim().toLowerCase();

    final items = _items.where((conversation) {
      if (query.isEmpty) return true;
      return conversation.displayName.toLowerCase().contains(query) ||
          conversation.lastMessage.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.chat),
      body: SafeArea(
        child: AdaptiveBody(
          maxWidth: 700,
          child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.2),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Icon(Icons.search, color: Colors.white.withValues(alpha: 0.7), size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(bottom: 12),
                        ),
                      ),
                    ),
                    if (query.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Clear',
                            style: TextStyle(
                              color: Color(0xFF2F6FD8),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                  ],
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
                                context.tr('noConversationsYet'),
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
                        controller: _scrollController,
                        padding: EdgeInsets.zero,
                        itemCount: items.length + (_loadingMore ? 1 : 0),
                        separatorBuilder: (context, index) =>
                            Divider(color: dividerColor, height: 1),
                        itemBuilder: (context, index) {
                          if (index == items.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          final item = items[index];
                          return ChatListItem(
                            name: item.displayName,
                            message: item.lastMessage.isEmpty
                                ? context.tr('noMessagesYet')
                                : item.lastMessage,
                            time: _formatConversationTime(
                              item.updatedAt,
                              localeCode,
                            ),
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
      ),
    );
  }

  String _formatConversationTime(DateTime? value, String localeCode) {
    if (value == null) return '--';
    return DateFormat.jm(localeCode).format(value.toLocal());
  }
}
