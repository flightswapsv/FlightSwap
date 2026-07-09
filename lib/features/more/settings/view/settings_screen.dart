import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../shared/more_ui.dart';

import '../../../../core/widgets/app_snackbar.dart';
import '../../../settings/data/repositories/settings_repository.dart';

class MoreSettingsScreen extends StatefulWidget {
  const MoreSettingsScreen({super.key});

  @override
  State<MoreSettingsScreen> createState() => _MoreSettingsScreenState();
}

class _MoreSettingsScreenState extends State<MoreSettingsScreen> {
  bool _isLoading = false;
  
  // Notification settings
  bool _swapRequests = true;
  bool _messages = true;
  bool _systemUpdates = false;

  // Privacy settings
  bool _hideEmployeeId = false;
  bool _showOnlineStatus = true;

  void _showError(String message) {
    showAppErrorSnackBar(context, message);
  }

  void _showSuccess(String message) {
    showAppSuccessSnackBar(context, message);
  }

  Future<void> _saveNotificationSettings() async {
    setState(() => _isLoading = true);
    try {
      final repo = context.read<SettingsRepository>();
      await repo.updateNotificationSettings({
        'swap_requests': _swapRequests,
        'messages': _messages,
        'system_updates': _systemUpdates,
      });
      _showSuccess(context.tr('settingsSaved') == 'settingsSaved' ? 'Settings Saved' : context.tr('settingsSaved'));
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _savePrivacySettings() async {
    setState(() => _isLoading = true);
    try {
      final repo = context.read<SettingsRepository>();
      await repo.updatePrivacySettings({
        'hide_employee_id': _hideEmployeeId,
        'show_online_status': _showOnlineStatus,
      });
      _showSuccess('Privacy Settings Saved');
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeCubit>().state;
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      appBar: MoreUi.simpleAppBar(context, title: context.tr('settings')),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: AdaptiveBody(
        maxWidth: 540,
        child: _isLoading 
            ? const Center(child: CircularProgressIndicator()) 
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                children: [
                  const Text('Theme', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  _SettingTile(
                    title: context.tr('darkMode'),
                    selected: mode == ThemeMode.dark,
                    onTap: () => context.read<ThemeCubit>().setTheme(ThemeMode.dark),
                  ),
                  _SettingTile(
                    title: context.tr('lightMode'),
                    selected: mode == ThemeMode.light,
                    onTap: () => context.read<ThemeCubit>().setTheme(ThemeMode.light),
                  ),
                  const SizedBox(height: 24),
                  const Text('Notifications', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  SwitchListTile(
                    title: const Text('Swap Requests', style: TextStyle(color: Colors.white70)),
                    value: _swapRequests,
                    onChanged: (val) {
                      setState(() => _swapRequests = val);
                      _saveNotificationSettings();
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Messages', style: TextStyle(color: Colors.white70)),
                    value: _messages,
                    onChanged: (val) {
                      setState(() => _messages = val);
                      _saveNotificationSettings();
                    },
                  ),
                  SwitchListTile(
                    title: const Text('System Updates', style: TextStyle(color: Colors.white70)),
                    value: _systemUpdates,
                    onChanged: (val) {
                      setState(() => _systemUpdates = val);
                      _saveNotificationSettings();
                    },
                  ),
                  const Divider(color: Colors.white24, height: 32),
                  const Text('Privacy', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  SwitchListTile(
                    title: const Text('Hide Employee ID', style: TextStyle(color: Colors.white70)),
                    value: _hideEmployeeId,
                    onChanged: (val) {
                      setState(() => _hideEmployeeId = val);
                      _savePrivacySettings();
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Show Online Status', style: TextStyle(color: Colors.white70)),
                    value: _showOnlineStatus,
                    onChanged: (val) {
                      setState(() => _showOnlineStatus = val);
                      _savePrivacySettings();
                    },
                  ),
                ],
              ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: MoreUi.divider(context))),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: MoreUi.text(context),
                  fontSize: AppFonts.s15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? Colors.white : const Color(0xFF2F6FD8),
                    width: 2,
                  ),
                  color: selected
                      ? (isDark ? Colors.white : const Color(0xFF2F6FD8))
                      : Colors.transparent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
