import 'dart:ui' as dart_ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/figma_background.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../reports/data/repositories/reports_repository.dart';
import '../support/data/datasources/support_remote_data_source.dart';
import '../support/data/repositories/support_repository.dart';
import '../widgets/more_menu_tile.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  int _supportCount = 0;
  int _reportsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadBadgeCounts();
  }

  Future<void> _loadBadgeCounts() async {
    if (!mounted) return;
    final auth = context.read<AuthRepository>();
    final reportsRepo = ReportsRepository(auth);
    final supportRepo = SupportRepository(
      SupportRemoteDataSource(tokenProvider: () => auth.token),
    );

    final support = await _safeCount(supportRepo.getBadgeCount());
    final reports = await _safeCount(reportsRepo.getReportsCount());

    if (!mounted) return;
    setState(() {
      _supportCount = support;
      _reportsCount = reports;
    });
  }

  Future<int> _safeCount(Future<int> future) async {
    try {
      return await future;
    } catch (_) {
      return 0;
    }
  }

  Future<void> _openAndRefresh(Future<Object?> routeFuture) async {
    await routeFuture;
    if (!mounted) return;
    _loadBadgeCounts();
  }

  @override
  Widget build(BuildContext context) {
    return FigmaBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
        body: SafeArea(
          child: AdaptiveBody(
            maxWidth: 540,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
              child: Column(
                children: [
                  MoreMenuTile(
                    title: context.tr('language'),
                    icon: Icons.translate,
                    onTap: () => _showLanguageBottomSheet(context),
                  ),
                  MoreMenuTile(
                    title: context.tr('notifications') == 'notifications'
                        ? 'Notification'
                        : context.tr('notifications'),
                    icon: Icons.notifications_none_rounded,
                    onTap: () => _openAndRefresh(
                      context.push(RouteNames.moreSettings),
                    ),
                  ),
                  MoreMenuTile(
                    title: context.tr('support'),
                    icon: Icons.help_outline_rounded,
                    badgeCount: _supportCount,
                    onTap: () => _openAndRefresh(
                      context.push(RouteNames.moreSupport, extra: 'Back'),
                    ),
                  ),
                  MoreMenuTile(
                    title: context.tr('reports'),
                    icon: Icons.error_outline_rounded,
                    badgeCount: _reportsCount,
                    onTap: () => _openAndRefresh(
                      context.push(RouteNames.moreReports),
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

  void _showLanguageBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final locCode = context.watch<LocaleCubit>().state.languageCode;
            return ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: BackdropFilter(
                filter: dart_ui.ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 1.0,
                      ),
                    ),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.tr('language'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close,
                                color: Colors.white, size: 22),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _langRow(
                        label: 'English',
                        selected: locCode == 'en',
                        onTap: () =>
                            context.read<LocaleCubit>().setLocale('en'),
                      ),
                      Divider(
                        color: Colors.white.withValues(alpha: 0.2),
                        height: 32,
                      ),
                      _langRow(
                        label: 'عربي',
                        selected: locCode == 'ar',
                        onTap: () =>
                            context.read<LocaleCubit>().setLocale('ar'),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _langRow({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
