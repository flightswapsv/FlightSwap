import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../data/repositories/settings_repository.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = false;

  
  bool _friendsNotification = true;
  bool _notFriendNotification = false;
  bool _matchingNotification = true;

  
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
      final repo = SettingsRepository(context.read<AuthRepository>());
      await repo.updateNotificationSettings({
        'friends_notification': _friendsNotification,
        'not_friend_notification': _notFriendNotification,
        'matching_notification': _matchingNotification,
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
      final repo = SettingsRepository(context.read<AuthRepository>());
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
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(context.tr('settings') == 'settings' ? 'Settings' : context.tr('settings')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  const Text('Notifications', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Friends notifications', style: TextStyle(color: Colors.white70)),
                    value: _friendsNotification,
                    onChanged: (val) {
                      setState(() => _friendsNotification = val);
                      _saveNotificationSettings();
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Non-friends notifications', style: TextStyle(color: Colors.white70)),
                    value: _notFriendNotification,
                    onChanged: (val) {
                      setState(() => _notFriendNotification = val);
                      _saveNotificationSettings();
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Matching notifications', style: TextStyle(color: Colors.white70)),
                    value: _matchingNotification,
                    onChanged: (val) {
                      setState(() => _matchingNotification = val);
                      _saveNotificationSettings();
                    },
                  ),
                  const Divider(color: Colors.white24, height: 32),
                  const Text('Privacy', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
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
