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
        child: AdaptiveBody(
          maxWidth: 700,
          child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Column(
            children: [
              Text(
                context.tr('chat'),
                style: TextStyle(
                  fontSize: AppFonts.s18,
                  fontWeight: FontWeight.w500,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 34,
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF394152),
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: searchBg,
                    hintText: 'Search',
                    hintStyle: TextStyle(
                      color: hintColor,
                      fontSize: AppFonts.s15,
                      fontWeight: FontWeight.w500,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 36,
                      maxWidth: 36,
                      minHeight: 34,
                      maxHeight: 34,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 4, right: 2),
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.search,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.primary),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.primary),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.primary),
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
