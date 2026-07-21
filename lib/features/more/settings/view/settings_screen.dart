import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/figma_background.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../settings/data/repositories/settings_repository.dart';

/// More → Notification — matches video design (3 toggles).
class MoreSettingsScreen extends StatefulWidget {
  const MoreSettingsScreen({super.key});

  @override
  State<MoreSettingsScreen> createState() => _MoreSettingsScreenState();
}

class _MoreSettingsScreenState extends State<MoreSettingsScreen> {
  bool _friendsNotification = true;
  bool _notFriendNotification = true;
  bool _matchingNotification = true;
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final repo = SettingsRepository(context.read<AuthRepository>());
      await repo.updateNotificationSettings({
        'friends_notification': _friendsNotification,
        'not_friend_notification': _notFriendNotification,
        'matching_notification': _matchingNotification,
      });
    } catch (e) {
      if (!mounted) return;
      showAppErrorSnackBar(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FigmaBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar:
            const AppBottomNavBar(currentItem: AppNavItem.more),
        body: SafeArea(
          child: AdaptiveBody(
            maxWidth: 540,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                              size: 14,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Back',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    children: [
                      _NotificationToggleCard(
                        label: 'Friends notification',
                        value: _friendsNotification,
                        onChanged: (v) {
                          setState(() => _friendsNotification = v);
                          _save();
                        },
                      ),
                      const SizedBox(height: 14),
                      _NotificationToggleCard(
                        label: 'not friend notification',
                        value: _notFriendNotification,
                        onChanged: (v) {
                          setState(() => _notFriendNotification = v);
                          _save();
                        },
                      ),
                      const SizedBox(height: 14),
                      _NotificationToggleCard(
                        label: 'Matching notification',
                        value: _matchingNotification,
                        onChanged: (v) {
                          setState(() => _matchingNotification = v);
                          _save();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationToggleCard extends StatelessWidget {
  const _NotificationToggleCard({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          CupertinoSwitch(
            value: value,
            activeTrackColor: const Color(0xFF3B78E7),
            inactiveTrackColor: Colors.white.withValues(alpha: 0.35),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
