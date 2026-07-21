import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_fonts.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/starry_background.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../../settings/data/repositories/settings_repository.dart';

class MatchingNotificationScreen extends StatefulWidget {
  const MatchingNotificationScreen({super.key});

  @override
  State<MatchingNotificationScreen> createState() => _MatchingNotificationScreenState();
}

class _MatchingNotificationScreenState extends State<MatchingNotificationScreen> {

  bool _match80to100 = true; 
  bool _match60to80 = false;
  bool _match40to60 = false;
  bool _match20to40 = false;
  bool _match0to20 = false;
  bool _saving = false;

  bool get _anyMatchingEnabled =>
      _match80to100 ||
      _match60to80 ||
      _match40to60 ||
      _match20to40 ||
      _match0to20;

  Future<void> _persistMatchingFlag() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      // Collection only exposes matching_notification boolean (not % ranges).
      final repo = SettingsRepository(context.read<AuthRepository>());
      await repo.updateNotificationSettings({
        'matching_notification': _anyMatchingEnabled,
      });
    } catch (e) {
      if (!mounted) return;
      showAppErrorSnackBar(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _setRange(void Function() apply) {
    setState(apply);
    _persistMatchingFlag();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = const Color(0xFF1E283E).withValues(alpha: 0.6); 

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarryBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Back',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    _buildToggleRow(
                      label: 'Matching 80% → 100%',
                      value: _match80to100,
                      onChanged: (v) => _setRange(() => _match80to100 = v),
                      bgColor: bgColor,
                    ),
                    const SizedBox(height: 16),
                    _buildToggleRow(
                      label: 'Matching 60% → 80%',
                      value: _match60to80,
                      onChanged: (v) => _setRange(() => _match60to80 = v),
                      bgColor: bgColor,
                    ),
                    const SizedBox(height: 16),
                    _buildToggleRow(
                      label: 'Matching 40% → 60%',
                      value: _match40to60,
                      onChanged: (v) => _setRange(() => _match40to60 = v),
                      bgColor: bgColor,
                    ),
                    const SizedBox(height: 16),
                    _buildToggleRow(
                      label: 'Matching 20% → 40%',
                      value: _match20to40,
                      onChanged: (v) => _setRange(() => _match20to40 = v),
                      bgColor: bgColor,
                    ),
                    const SizedBox(height: 16),
                    _buildToggleRow(
                      label: 'Matching 0% → 20%',
                      value: _match0to20,
                      onChanged: (v) => _setRange(() => _match0to20 = v),
                      bgColor: bgColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24, width: 1.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: AppFonts.s16,
              fontWeight: FontWeight.w600,
            ),
          ),
          CupertinoSwitch(
            value: value,
            activeColor: const Color(0xFF3B78E7),
            trackColor: Colors.grey.withValues(alpha: 0.5),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
