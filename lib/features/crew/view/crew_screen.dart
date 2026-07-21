import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/figma_background.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../../chat/data/repositories/chat_repository.dart';
import '../data/crew_user.dart';

class CrewScreen extends StatefulWidget {
  const CrewScreen({super.key});

  @override
  State<CrewScreen> createState() => _CrewScreenState();
}

class _CrewScreenState extends State<CrewScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final ChatRepository _repository;

  bool _loading = true;
  String? _error;
  List<CrewUser> _users = const [];

  @override
  void initState() {
    super.initState();
    _repository = ChatRepository(context.read<AuthRepository>());
    _searchController.addListener(() => _loadUsers());
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final query = _searchController.text.trim();
      final users = await _repository.searchCrewUsers(
        search: query.isEmpty ? null : query,
        status: 'active',
      );
      if (!mounted) return;
      setState(() {
        _users = users;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = errorMessageFrom(
          e,
          fallback: context.tr('loadFailed'),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final friends = _users.where((item) => item.isFriend).toList();
    final others = _users.where((item) => !item.isFriend).toList();

    return FigmaBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        extendBody: true,
        bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.crew),
        body: SafeArea(
          child: AdaptiveBody(
            maxWidth: 540,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFB6BBC2)),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        const Icon(Icons.search,
                            color: Color(0xFF8C8F99), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: context.tr('employeeId') == 'employeeId'
                                  ? 'Employee id'
                                  : context.tr('employeeId'),
                              hintStyle: const TextStyle(
                                color: Color(0xFF8C8F99),
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.only(bottom: 12),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _loadUsers,
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              context.tr('search') == 'search'
                                  ? 'Search'
                                  : context.tr('search'),
                              style: const TextStyle(
                                color: AppColors.primaryTab,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _error != null
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _error!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    FilledButton(
                                      onPressed: _loadUsers,
                                      child: Text(context.tr('retry')),
                                    ),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: _loadUsers,
                                child: ListView(
                                  children: [
                                    ...friends.map(
                                      (item) => _buildCrewItem(
                                        item.user.fullName,
                                        employeeId: item.user.employeeId,
                                        isFriend: true,
                                      ),
                                    ),
                                    if (others.isNotEmpty) ...[
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Divider(
                                                color: Colors.white
                                                    .withValues(alpha: 0.15),
                                              ),
                                            ),
                                            const Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 16,
                                              ),
                                              child: Text(
                                                'Not friend',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Divider(
                                                color: Colors.white
                                                    .withValues(alpha: 0.15),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      ...others.map(
                                        (item) => _buildCrewItem(
                                          item.user.fullName,
                                          employeeId: item.user.employeeId,
                                          isFriend: false,
                                        ),
                                      ),
                                    ],
                                    if (_users.isEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 80),
                                        child: Center(
                                          child: Text(
                                            context.tr('noTripsFound'),
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrewItem(
    String name, {
    String? employeeId,
    required bool isFriend,
  }) {
    final subtitle = (employeeId ?? '').trim();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: subtitle.isEmpty ? 60 : 68,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        children: [
          Icon(
            Icons.person_outline,
            color: isFriend ? AppColors.success : Colors.white,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.more_vert, color: Colors.white, size: 20),
        ],
      ),
    );
  }
}
