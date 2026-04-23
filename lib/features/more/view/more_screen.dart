import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../shared/more_ui.dart';
import '../widgets/more_menu_tile.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: SafeArea(
        child: AdaptiveBody(
          maxWidth: 540,
          child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            children: [
              Text(
                context.tr('more'),
                style: TextStyle(
                  color: MoreUi.text(context),
                  fontSize: AppFonts.s18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              MoreMenuTile(
                title: context.tr('vacation'),
                onTap: () => context.push(RouteNames.moreVacation),
              ),
              MoreMenuTile(
                title: context.tr('reports'),
                onTap: () => context.push(RouteNames.moreReports),
              ),
              MoreMenuTile(
                title: context.tr('language'),
                onTap: () => context.push(RouteNames.moreLanguage),
              ),
              MoreMenuTile(
                title: context.tr('settings'),
                onTap: () => context.push(RouteNames.moreSettings),
              ),
              MoreMenuTile(
                title: context.tr('support'),
                onTap: () => context.push(RouteNames.moreSupport),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}
