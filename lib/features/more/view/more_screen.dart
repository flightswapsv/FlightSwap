import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            children: [
              Text(
                'More',
                style: TextStyle(
                  color: MoreUi.text(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              MoreMenuTile(
                title: 'Vacation',
                onTap: () => context.push(RouteNames.moreVacation),
              ),
              MoreMenuTile(
                title: 'Reports',
                onTap: () => context.push(RouteNames.moreReports),
              ),
              MoreMenuTile(
                title: 'Language',
                onTap: () => context.push(RouteNames.moreLanguage),
              ),
              MoreMenuTile(
                title: 'Settings',
                onTap: () => context.push(RouteNames.moreSettings),
              ),
              MoreMenuTile(
                title: 'Support',
                onTap: () => context.push(RouteNames.moreSupport),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
