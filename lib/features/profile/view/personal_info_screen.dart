import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../data/datasources/profile_remote_data_source.dart';
import '../data/repositories/profile_repository.dart';
import 'profile_screen.dart';

class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = context.read<AuthRepository>();
    final authCubit = context.read<AuthCubit>();

    return BlocProvider(
      create: (_) => ProfileCubit(
        repository: ProfileRepository(
          remote: ProfileRemoteDataSource(
            tokenProvider: () => authRepository.token,
          ),
          authRepository: authRepository,
        ),
        authCubit: authCubit,
      )..load(),
      child: const _PersonalInfoPage(),
    );
  }
}

class _PersonalInfoPage extends StatelessWidget {
  const _PersonalInfoPage();

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              previous.error != current.error && current.error != null,
          listener: (context, state) {
            showAppErrorSnackBar(context, state.error!);
          },
        ),
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              previous.successMessage != current.successMessage &&
              current.successMessage != null,
          listener: (context, state) {
            showAppSuccessSnackBar(context, state.successMessage!);
          },
        ),
      ],
      child: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          final authUser = context.select(
            (AuthCubit cubit) => cubit.state.user,
          );
          final user = state.user ?? authUser;

          return _PersonalInfoView(user: user, state: state);
        },
      ),
    );
  }
}

class _PersonalInfoView extends StatefulWidget {
  const _PersonalInfoView({required this.user, required this.state});

  final UserModel? user;
  final ProfileState state;

  @override
  State<_PersonalInfoView> createState() => _PersonalInfoViewState();
}

class _PersonalInfoViewState extends State<_PersonalInfoView> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _syncControllers(widget.user);
  }

  @override
  void didUpdateWidget(covariant _PersonalInfoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      _syncControllers(widget.user);
    }
  }

  void _syncControllers(UserModel? user) {
    _phoneController.text = user?.phone ?? '';
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  bool _isSaving(String key) => widget.state.savingFields.contains(key);
  bool _isEditing(String key) => widget.state.editingFields.contains(key);

  Future<void> _saveField(String key, TextEditingController controller) {
    return context.read<ProfileCubit>().saveField(
      key: key,
      value: controller.text.trim(),
    );
  }

  void _toggleEditing(String key) {
    context.read<ProfileCubit>().toggleEditing(key);
  }

  Future<void> _toggleProfileVisibility() async {
    final user = widget.user;
    if (user == null) return;

    await context.read<ProfileCubit>().updateVisibility(
      profileVisible: !(user.profileVisible ?? false),
      phoneVisible: null,
    );
  }

  Future<void> _togglePhoneVisibility() async {
    final user = widget.user;
    if (user == null) return;

    await context.read<ProfileCubit>().updateVisibility(
      profileVisible: null,
      phoneVisible: !(user.phoneVisible ?? false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: GestureDetector(
          onTap: () => context.pop(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
                SizedBox(width: 4),
                Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: user == null
            ? Center(child: Text(context.tr('noProfileDataAvailable'), style: const TextStyle(color: Colors.white)))
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Column(
                  children: [
                    if (widget.state.isLoading)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: LinearProgressIndicator(),
                      ),
                    _buildAvatarHeader(user, showCamera: true),
                    const SizedBox(height: 32),
                    // Full name row
                    _FigmaInfoRow(
                      text: 'Full name : ${user.fullName}',
                      trailing: _buildEditIcon(),
                    ),
                    const SizedBox(height: 16),
                    // Phone row
                    _FigmaInfoRow(
                      text: 'Phone : ${_phoneController.text}',
                      trailing: _isEditing('phone')
                          ? _buildSaveIcon(() => _saveField('phone', _phoneController))
                          : _isSaving('phone')
                              ? _buildSpinner()
                              : _buildEditIcon(onTap: () => _toggleEditing('phone')),
                    ),
                    const SizedBox(height: 16),
                    // Email row
                    _FigmaInfoRow(
                      text: 'Email : ${user.email ?? ''}',
                      trailing: _buildEditIcon(),
                    ),
                    const SizedBox(height: 16),
                    // Auto notification row
                    _FigmaInfoRow(
                      text: 'Auto notification',
                      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
                    ),
                    const SizedBox(height: 16),
                    // Phone visibility row
                    _FigmaToggleRow(
                      label: 'Phone visibility',
                      value: user.phoneVisible ?? false,
                      isSaving: _isSaving('phone_visible'),
                      onToggle: _togglePhoneVisibility,
                    ),
                    const SizedBox(height: 16),
                    // Profile visibility row
                    _FigmaToggleRow(
                      label: 'Profile visibility',
                      value: user.profileVisible ?? false,
                      isSaving: _isSaving('profile_visible'),
                      onToggle: _toggleProfileVisibility,
                    ),
                    const SizedBox(height: 16),
                    // Roster visibility row
                    _FigmaToggleRow(
                      label: 'Roster visibility',
                      value: true,
                      isSaving: false,
                      onToggle: () async {},
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildEditIcon({VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: const Icon(Icons.edit_outlined, color: Colors.white54, size: 22),
    );
  }

  Widget _buildSaveIcon(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: const Icon(Icons.done_outline, color: Color(0xFF35E26B), size: 22),
    );
  }

  Widget _buildSpinner() {
    return const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
    );
  }

  Widget _buildAvatarHeader(UserModel user, {bool showCamera = false}) {
    final provider = _resolveAvatarProvider(null, user.profileImageUrl);
    return Center(
      child: Stack(
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: provider != null
                  ? DecorationImage(image: provider, fit: BoxFit.cover)
                  : null,
            ),
            child: provider == null
                ? ClipOval(
                    child: Container(
                      color: const Color(0xFFD9D9D9),
                      child: const Icon(Icons.person, size: 60, color: Colors.white54),
                    ),
                  )
                : null,
          ),
          if (showCamera)
            Positioned(
              bottom: 0,
              right: 10,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade700,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24, width: 1),
                ),
                child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 18),
              ),
            ),
        ],
      ),
    );
  }

  ImageProvider<Object>? _resolveAvatarProvider(String? localPath, String? remotePath) {
    final local = localPath?.trim() ?? '';
    if (local.isNotEmpty) {
      return null;
    }

    final remote = remotePath?.trim() ?? '';
    if (remote.isEmpty) return null;

    if (remote.startsWith('http://') || remote.startsWith('https://')) {
      return NetworkImage(remote);
    }

    final normalized = remote.startsWith('/')
        ? '${AppConstants.baseUrl}$remote'
        : '${AppConstants.baseUrl}/$remote';
    return NetworkImage(normalized);
  }
}

/// A single info row matching the Figma design: text on left, trailing widget on right
/// Inside a rounded semi-transparent card.
class _FigmaInfoRow extends StatelessWidget {
  const _FigmaInfoRow({
    required this.text,
    required this.trailing,
  });

  final String text;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          trailing,
        ],
      ),
    );
  }
}

/// A toggle row matching Figma: label on left, toggle switch + eye icon on right
class _FigmaToggleRow extends StatelessWidget {
  const _FigmaToggleRow({
    required this.label,
    required this.value,
    required this.isSaving,
    required this.onToggle,
  });

  final String label;
  final bool value;
  final bool isSaving;
  final Future<void> Function() onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          if (isSaving)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          else ...[
            SizedBox(
              height: 28,
              child: Switch(
                value: value,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.primary,
                inactiveThumbColor: Colors.grey.shade400,
                inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.visibility_off_outlined,
              color: Colors.white.withValues(alpha: 0.5),
              size: 20,
            ),
          ],
        ],
      ),
    );
  }
}
