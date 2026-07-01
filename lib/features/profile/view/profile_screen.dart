import 'dart:io';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../auth/data/models/registration_options_model.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../data/datasources/profile_remote_data_source.dart';
import '../data/repositories/profile_repository.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
      child: const _ProfilePage(),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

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
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == AuthStatus.unauthenticated) {
              context.go(RouteNames.login);
            }
          },
        ),
      ],
      child: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          final authUser = context.select(
            (AuthCubit cubit) => cubit.state.user,
          );
          final user = state.user ?? authUser;

          return _ProfileView(user: user, state: state);
        },
      ),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView({required this.user, required this.state});

  final UserModel? user;
  final ProfileState state;

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  static const List<String> _baseAirportOptions = [
    'JED',
    'RUH',
    'DMM',
    'MED',
    'ABT',
    'TIF',
    'GIZ',
    'HAS',
    'EAM',
    'AJF',
    'ELQ',
    'ULH',
    'AHB',
    'TUU',
    'NUM',
  ];

  final ImagePicker _imagePicker = ImagePicker();
  late final TextEditingController _baseController;
  late final TextEditingController _employeeIdController;
  late final TextEditingController _companyController;
  late final TextEditingController _positionController;
  late final TextEditingController _planeTypeController;
  late final TextEditingController _phoneController;
  String? _localProfileImagePath;

  @override
  void initState() {
    super.initState();
    _baseController = TextEditingController();
    _employeeIdController = TextEditingController();
    _companyController = TextEditingController();
    _positionController = TextEditingController();
    _planeTypeController = TextEditingController();
    _phoneController = TextEditingController();
    _syncControllers(widget.user);
  }

  @override
  void didUpdateWidget(covariant _ProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      _syncControllers(widget.user);
      if (oldWidget.user?.profileImageUrl != widget.user?.profileImageUrl) {
        _localProfileImagePath = null;
      }
    }
  }

  void _syncControllers(UserModel? user) {
    _baseController.text = user?.countryBase ?? '';
    _employeeIdController.text = user?.employeeId ?? '';
    _companyController.text = user?.airlineName ?? '';
    _positionController.text = user?.positionName ?? '';
    _planeTypeController.text = user?.planeTypeName ?? '';
    _phoneController.text = user?.phone ?? '';
  }

  @override
  void dispose() {
    _baseController.dispose();
    _employeeIdController.dispose();
    _companyController.dispose();
    _positionController.dispose();
    _planeTypeController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool _isSaving(String key) => widget.state.savingFields.contains(key);

  Future<void> _showDeleteConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (!mounted || confirmed != true) return;
    await context.read<ProfileCubit>().deleteAccount();
  }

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

  Future<void> _pickAndUploadProfileImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 72,
        maxWidth: 1280,
        maxHeight: 1280,
      );
      if (!mounted || image == null) return;

      setState(() => _localProfileImagePath = image.path);

      final ok = await context.read<ProfileCubit>().saveProfileImage(
        image.path,
      );
      if (!mounted) return;

      if (!ok) {
        setState(() => _localProfileImagePath = null);
      }
    } catch (_) {
      if (!mounted) return;
      showAppErrorSnackBar(context, context.tr('couldNotPickImage'));
    }
  }

  Future<void> _pickBaseAirport() async {
    if (_isSaving('country_base')) return;

    final options = widget.state.registrationOptions.airports
        .map((e) => e.label)
        .toList();

    final selected = await showDialog<String>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => _BaseAirportPickerDialog(
        initialValue: _baseController.text.trim(),
        options: options.isEmpty ? _baseAirportOptions : options,
      ),
    );

    if (!mounted || selected == null) return;

    final normalized = selected.trim().toUpperCase();
    if (normalized.isEmpty || normalized == _baseController.text.trim()) return;

    _baseController.text = normalized;
    await _saveField('country_base', _baseController);
  }

  Future<void> _pickAirline() async {
    if (_isSaving('airline_id')) return;

    final options = widget.state.registrationOptions.airlines;
    if (options.isEmpty) return;

    final selected = await showDialog<RegistrationOption>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => _OptionsPickerDialog(
        title: context.tr('airline'),
        options: options,
        initialId: widget.user?.airlineId,
      ),
    );

    if (!mounted || selected == null) return;
    if (selected.id == widget.user?.airlineId) return;

    await context.read<ProfileCubit>().saveField(
      key: 'airline_id',
      value: selected.id,
      extras: {'airline_name': selected.label},
    );
  }

  Future<void> _pickPosition() async {
    if (_isSaving('position_id')) return;

    final options = widget.state.registrationOptions.positions;
    if (options.isEmpty) return;

    final selected = await showDialog<RegistrationOption>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => _OptionsPickerDialog(
        title: context.tr('position'),
        options: options,
        initialId: widget.user?.positionId,
      ),
    );

    if (!mounted || selected == null) return;
    if (selected.id == widget.user?.positionId) return;

    await context.read<ProfileCubit>().saveField(
      key: 'position_id',
      value: selected.id,
      extras: {'position_name': selected.label},
    );
  }

  Future<void> _pickPlaneType() async {
    if (_isSaving('plane_type_id')) return;

    final options = widget.state.registrationOptions.planeTypes;
    if (options.isEmpty) return;

    final selected = await showDialog<RegistrationOption>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => _OptionsPickerDialog(
        title: context.tr('aircraft'),
        options: options,
        initialId: widget.user?.planeTypeId,
      ),
    );

    if (!mounted || selected == null) return;
    if (selected.id == widget.user?.planeTypeId) return;

    await context.read<ProfileCubit>().saveField(
      key: 'plane_type_id',
      value: selected.id,
      extras: {'plane_type_name': selected.label},
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLoggingOut =
        context.watch<AuthCubit>().state.status == AuthStatus.loading;

    final bgColor = isDark ? AppColors.darkBackground : const Color(0xFFF3F3F3);
    final cardColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFE9EBF0);
    final dividerColor = isDark
        ? const Color(0xFF303030)
        : const Color(0xFFD8D9E2);
    final titleColor = isDark ? Colors.white : AppColors.primary;
    final mainTextColor = isDark ? Colors.white : AppColors.primary;
    final valueTextColor = isDark ? Colors.white : AppColors.primary;
    final iconColor = isDark ? Colors.white : AppColors.primary;
    final passiveEyeColor = const Color(0xFFB6B6B6);

    return Scaffold(
      backgroundColor: bgColor,
      bottomNavigationBar: const AppBottomNavBar(
        currentItem: AppNavItem.profile,
      ),
      body: SafeArea(
        child: AdaptiveBody(
          maxWidth: 640,
          child: user == null
            ? Center(child: Text(context.tr('noProfileDataAvailable')))
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                child: Column(
                  children: [
                    Text(
                      context.tr('profile'),
                      style: TextStyle(
                        fontSize: AppFonts.s18,
                        fontWeight: FontWeight.w500,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _HeaderSection(
                      user: user,
                      isDark: isDark,
                      localProfileImagePath: _localProfileImagePath,
                      imageSaving: _isSaving('profile_image'),
                      onEditImage: _pickAndUploadProfileImage,
                    ),
                    const SizedBox(height: 16),
                    if (widget.state.isLoading)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: LinearProgressIndicator(),
                      ),
                    Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          _ProfileSelectableRow(
                            label: context.tr('baseAirport'),
                            value: _baseController.text,
                            icon: Icons.location_on_outlined,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: dividerColor,
                            isSaving: _isSaving('country_base'),
                            onTap: _pickBaseAirport,
                          ),
                          _ProfileEditableRow(
                            label: context.tr('employeeId'),
                            fieldKey: 'employee_id',
                            controller: _employeeIdController,
                            icon: Icons.badge_outlined,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: dividerColor,
                            isEditing: _isEditing('employee_id'),
                            isSaving: _isSaving('employee_id'),
                            onEdit: () => _toggleEditing('employee_id'),
                            onSave: () => _saveField(
                              'employee_id',
                              _employeeIdController,
                            ),
                          ),
                          _ProfileSelectableRow(
                            label: context.tr('company'),
                            value: _companyController.text,
                            icon: Icons.airlines_outlined,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: dividerColor,
                            isSaving: _isSaving('airline_id'),
                            onTap: _pickAirline,
                          ),
                          _ProfileSelectableRow(
                            label: context.tr('position'),
                            value: _positionController.text,
                            icon: Icons.work_outline,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: dividerColor,
                            isSaving: _isSaving('position_id'),
                            onTap: _pickPosition,
                          ),
                          _ProfileSelectableRow(
                            label: context.tr('aircraft'),
                            value: _planeTypeController.text,
                            icon: Icons.flight_outlined,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: dividerColor,
                            isSaving: _isSaving('plane_type_id'),
                            onTap: _pickPlaneType,
                          ),
                          _ProfileEditableRow(
                            label: context.tr('phone'),
                            fieldKey: 'phone',
                            controller: _phoneController,
                            icon: Icons.phone_outlined,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: dividerColor,
                            isEditing: _isEditing('phone'),
                            isSaving: _isSaving('phone'),
                            keyboardType: TextInputType.phone,
                            onEdit: () => _toggleEditing('phone'),
                            onSave: () => _saveField('phone', _phoneController),
                          ),
                          _ProfileRow(
                            label: context.tr('profileVisibility'),
                            value: '',
                            icon: Icons.remove_red_eye_outlined,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: dividerColor,
                            trailing: _isSaving('profile_visible')
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: _toggleProfileVisibility,
                                    child: Icon(
                                      (user.profileVisible ?? false)
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: (user.profileVisible ?? false)
                                          ? passiveEyeColor
                                          : iconColor,
                                      size: 26,
                                    ),
                                  ),
                          ),
                          _ProfileRow(
                            label: context.tr('phoneVisibility'),
                            value: '',
                            icon: Icons.smartphone_outlined,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: Colors.transparent,
                            trailing: _isSaving('phone_visible')
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: _togglePhoneVisibility,
                                    child: Icon(
                                      (user.phoneVisible ?? false)
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: (user.phoneVisible ?? false)
                                          ? passiveEyeColor
                                          : iconColor,
                                      size: 26,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: isLoggingOut
                            ? null
                            : () => context.read<AuthCubit>().logout(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF24841),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        icon: isLoggingOut
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.logout, size: 22),
                        label: Text(
                          isLoggingOut
                              ? context.tr('loading')
                              : context.tr('logOut'),
                          style: const TextStyle(
                            fontSize: AppFonts.s16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DeleteAccountButton(
                      isDeleting: widget.state.isDeleting,
                      onTap: _showDeleteConfirmation,
                    ),
                  ],
                ),
              ),
          ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({
    required this.user,
    required this.isDark,
    required this.onEditImage,
    required this.imageSaving,
    this.localProfileImagePath,
  });

  final UserModel user;
  final bool isDark;
  final VoidCallback onEditImage;
  final bool imageSaving;
  final String? localProfileImagePath;

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : AppColors.primary;
    final displayName = user.fullName.isEmpty
        ? context.tr('unknownUser')
        : user.fullName;
    final positionName = (user.positionName ?? '').trim();
    final roleLabel = positionName.isEmpty ? context.tr('none') : positionName;
    final avatarProvider = _resolveAvatarProvider(
      localProfileImagePath,
      user.profileImageUrl,
    );
    final status = _normalizeStatus(user.status);
    final statusLabel = switch (status) {
      _ProfileStatus.active => context.tr('statusActive'),
      _ProfileStatus.blocked => context.tr('statusBlocked'),
      _ProfileStatus.inactive => context.tr('statusInactive'),
    };
    final statusBackground = switch (status) {
      _ProfileStatus.active => const Color(
        0xFFD8F2E3,
      ).withValues(alpha: isDark ? 0.20 : 1),
      _ProfileStatus.blocked => const Color(
        0xFFF8D4D4,
      ).withValues(alpha: isDark ? 0.20 : 1),
      _ProfileStatus.inactive => const Color(
        0xFFF6D7D7,
      ).withValues(alpha: isDark ? 0.18 : 1),
    };
    final statusColor = switch (status) {
      _ProfileStatus.active => const Color(0xFF2D9E59),
      _ProfileStatus.blocked => const Color(0xFFB46D6D),
      _ProfileStatus.inactive => const Color(0xFFB46D6D),
    };
    final statusIcon = switch (status) {
      _ProfileStatus.active => Icons.check_circle_outline,
      _ProfileStatus.blocked => Icons.block_outlined,
      _ProfileStatus.inactive => Icons.sentiment_dissatisfied_outlined,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF4E86D0), Color(0xFF58A9B7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: AppColors.primary, width: 4),
              ),
              alignment: Alignment.center,
              child: ClipOval(
                child: avatarProvider == null
                    ? Text(
                        _initial(displayName),
                        style: const TextStyle(
                          fontSize: AppFonts.s50,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFECECEC),
                        ),
                      )
                    : Image(
                        image: avatarProvider,
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Text(
                          _initial(displayName),
                          style: const TextStyle(
                            fontSize: AppFonts.s50,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFECECEC),
                          ),
                        ),
                      ),
              ),
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: GestureDetector(
                onTap: imageSaving ? null : onEditImage,
                child: Container(
                  width: 31,
                  height: 31,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.darkBackground : Colors.white,
                      width: 2,
                    ),
                  ),
                  child: imageSaving
                      ? const Center(
                          child: SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.edit_outlined,
                          color: Colors.white,
                          size: 17,
                        ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFonts.s16,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        roleLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFonts.s15,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, color: statusColor, size: 15),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: AppFonts.s12,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _initial(String name) {
    if (name.trim().isEmpty) return 'Y';
    return name.trim().substring(0, 1).toUpperCase();
  }

  static _ProfileStatus _normalizeStatus(String? status) {
    final normalized = (status ?? '').trim().toLowerCase();
    if (normalized.contains('block') || normalized.contains('ban')) {
      return _ProfileStatus.blocked;
    }
    if (normalized.contains('inactive') ||
        normalized.contains('not active') ||
        normalized == '0') {
      return _ProfileStatus.inactive;
    }
    if (normalized.isEmpty ||
        normalized.contains('active') ||
        normalized == '1' ||
        normalized.contains('approved') ||
        normalized.contains('enabled')) {
      return _ProfileStatus.active;
    }
    return _ProfileStatus.active;
  }

  static ImageProvider<Object>? _resolveAvatarProvider(
    String? localPath,
    String? remotePath,
  ) {
    final local = localPath?.trim() ?? '';
    if (local.isNotEmpty) {
      return FileImage(File(local));
    }

    final remote = remotePath?.trim() ?? '';
    if (remote.isEmpty) return null;

    if (_looksLikeLocalPath(remote)) {
      return FileImage(File(remote));
    }

    if (remote.startsWith('http://') || remote.startsWith('https://')) {
      return NetworkImage(remote);
    }

    final normalized = remote.startsWith('/')
        ? '${AppConstants.baseUrl}$remote'
        : '${AppConstants.baseUrl}/$remote';
    return NetworkImage(normalized);
  }

  static bool _looksLikeLocalPath(String value) {
    return value.startsWith('/data/') ||
        value.startsWith('/var/') ||
        value.startsWith('/private/') ||
        value.startsWith('/Users/');
  }
}

class _DeleteAccountButton extends StatelessWidget {
  const _DeleteAccountButton({
    required this.isDeleting,
    required this.onTap,
  });

  final bool isDeleting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const deleteColor = Color(0xFFF24841);

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: isDeleting ? null : onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: deleteColor,
          side: const BorderSide(color: deleteColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        icon: isDeleting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: deleteColor,
                ),
              )
            : const Icon(Icons.delete_outline, size: 22),
        label: Text(
          isDeleting
              ? context.tr('loading')
              : context.tr('deleteAccount'),
          style: const TextStyle(
            fontSize: AppFonts.s16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _DeleteAccountDialog extends StatelessWidget {
  const _DeleteAccountDialog();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogFill = isDark
        ? const Color(0xFF121826).withValues(alpha: 0.96)
        : const Color(0xFFF7F9FE).withValues(alpha: 0.98);
    final textColor = isDark ? Colors.white : AppColors.primary;

    return _ProfilePopupOverlay(
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 340),
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          decoration: BoxDecoration(
            color: dialogFill,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFF24841).withValues(alpha: 0.5),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFF24841).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_forever_outlined,
                  color: Color(0xFFF24841),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.tr('deleteAccountConfirmTitle'),
                style: TextStyle(
                  fontSize: AppFonts.s18,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                context.tr('deleteAccountConfirmMessage'),
                style: TextStyle(
                  fontSize: AppFonts.s13,
                  fontWeight: FontWeight.w500,
                  color: textColor.withValues(alpha: 0.7),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: textColor,
                        side: BorderSide(
                          color: textColor.withValues(alpha: 0.3),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      child: Text(
                        context.tr('cancel'),
                        style: const TextStyle(
                          fontSize: AppFonts.s14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF24841),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      child: Text(
                        context.tr('deleteAccount'),
                        style: const TextStyle(
                          fontSize: AppFonts.s14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _ProfileStatus { active, inactive, blocked }

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.labelColor,
    required this.valueColor,
    required this.dividerColor,
    required this.trailing,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color labelColor;
  final Color valueColor;
  final Color dividerColor;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 49,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: dividerColor)),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 23),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppFonts.s14,
                fontWeight: FontWeight.w700,
                color: labelColor,
              ),
            ),
          ),
          if (value.isNotEmpty)
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFonts.s13,
                  fontWeight: FontWeight.w500,
                  color: valueColor,
                ),
              ),
            ),
          const SizedBox(width: 10),
          trailing,
        ],
      ),
    );
  }
}

class _ProfileEditableRow extends StatelessWidget {
  const _ProfileEditableRow({
    required this.label,
    required this.fieldKey,
    required this.controller,
    required this.icon,
    required this.iconColor,
    required this.labelColor,
    required this.valueColor,
    required this.dividerColor,
    required this.isEditing,
    required this.isSaving,
    required this.onEdit,
    required this.onSave,
    this.keyboardType,
  });

  final String label;
  final String fieldKey;
  final TextEditingController controller;
  final IconData icon;
  final Color iconColor;
  final Color labelColor;
  final Color valueColor;
  final Color dividerColor;
  final bool isEditing;
  final bool isSaving;
  final VoidCallback onEdit;
  final VoidCallback onSave;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 49),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: dividerColor)),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 23),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFonts.s14,
                fontWeight: FontWeight.w700,
                color: labelColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: isEditing
                ? TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    autofocus: true,
                    maxLines: 1,
                    textAlign: TextAlign.end,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => onSave(),
                    style: TextStyle(
                      fontSize: AppFonts.s13,
                      fontWeight: FontWeight.w500,
                      color: valueColor,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  )
                : Text(
                    controller.text,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFonts.s13,
                      fontWeight: FontWeight.w500,
                      color: valueColor,
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          if (isSaving)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            GestureDetector(
              onTap: isEditing ? onSave : onEdit,
              child: Icon(
                isEditing ? Icons.done_outline : Icons.edit_outlined,
                color: isEditing ? const Color(0xFF35E26B) : iconColor,
                size: 25,
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileSelectableRow extends StatelessWidget {
  const _ProfileSelectableRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.labelColor,
    required this.valueColor,
    required this.dividerColor,
    required this.isSaving,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color labelColor;
  final Color valueColor;
  final Color dividerColor;
  final bool isSaving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayValue = value.trim().isEmpty ? '--' : value.trim();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isSaving ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 49),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: dividerColor)),
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 23),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: AppFonts.s14,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayValue,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFonts.s13,
                      fontWeight: FontWeight.w600,
                      color: valueColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isSaving)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Icon(Icons.edit_outlined, color: iconColor, size: 21),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BaseAirportPickerDialog extends StatefulWidget {
  const _BaseAirportPickerDialog({
    required this.initialValue,
    required this.options,
  });

  final String initialValue;
  final List<String> options;

  @override
  State<_BaseAirportPickerDialog> createState() =>
      _BaseAirportPickerDialogState();
}

class _BaseAirportPickerDialogState extends State<_BaseAirportPickerDialog> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialValue.trim());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final searchText = _searchController.text.trim().toUpperCase();
    final options = widget.options
        .where((item) => item.contains(searchText))
        .toList();
    final dialogFill = isDark
        ? const Color(0xFF121826).withValues(alpha: 0.92)
        : const Color(0xFFF7F9FE).withValues(alpha: 0.96);

    return _ProfilePopupOverlay(
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                decoration: BoxDecoration(
                  color: dialogFill,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primary, width: 1.2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        textCapitalization: TextCapitalization.characters,
                        style: TextStyle(
                          color: isDark ? Colors.white : AppColors.primary,
                          fontSize: AppFonts.s14,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: context.tr('baseAirport'),
                          hintStyle: TextStyle(
                            color: isDark
                                ? const Color(0xFF8C99B3)
                                : const Color(0xFFA3AEC4),
                            fontSize: AppFonts.s14,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: options.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                child: Text(
                                  context.tr('noAirportsFound'),
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : AppColors.primary,
                                    fontSize: AppFonts.s14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: options.length,
                              separatorBuilder: (context, index) => Divider(
                                height: 1,
                                color: isDark
                                    ? const Color(0xFF2B3445)
                                    : const Color(0xFFE1E6F2),
                              ),
                              itemBuilder: (context, index) {
                                final item = options[index];
                                return InkWell(
                                  onTap: () => Navigator.of(context).pop(item),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item,
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontSize: AppFonts.s16,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          width: 20,
                                          height: 20,
                                          margin: const EdgeInsets.only(left: 8),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: AppColors.primary,
                                            ),
                                            borderRadius: BorderRadius.circular(3),
                                            color: item == widget.initialValue
                                                ? AppColors.primary
                                                : Colors.transparent,
                                          ),
                                          child: item == widget.initialValue
                                              ? const Icon(
                                                  Icons.check,
                                                  size: 14,
                                                  color: Colors.white,
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfilePopupOverlay extends StatelessWidget {
  const _ProfilePopupOverlay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.32)
                    : Colors.white.withValues(alpha: 0.26),
              ),
            ),
          ),
        ),
        Center(child: child),
      ],
    );
  }
}

class _OptionsPickerDialog extends StatefulWidget {
  const _OptionsPickerDialog({
    required this.title,
    required this.options,
    this.initialId,
  });

  final String title;
  final List<RegistrationOption> options;
  final int? initialId;

  @override
  State<_OptionsPickerDialog> createState() => _OptionsPickerDialogState();
}

class _OptionsPickerDialogState extends State<_OptionsPickerDialog> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final searchText = _searchController.text.trim().toLowerCase();
    final options = widget.options.where((item) {
      if (searchText.isEmpty) return true;
      return item.label.toLowerCase().contains(searchText);
    }).toList();

    final dialogFill = isDark
        ? const Color(0xFF121826).withValues(alpha: 0.92)
        : const Color(0xFFF7F9FE).withValues(alpha: 0.96);

    return _ProfilePopupOverlay(
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340, maxHeight: 500),
                padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                decoration: BoxDecoration(
                  color: dialogFill,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primary, width: 1.2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.primary,
                        fontSize: AppFonts.s18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(
                          color: isDark ? Colors.white : AppColors.primary,
                          fontSize: AppFonts.s14,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: context.tr('search'),
                          hintStyle: TextStyle(
                            color: isDark
                                ? const Color(0xFF8C99B3)
                                : const Color(0xFFA3AEC4),
                            fontSize: AppFonts.s14,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: options.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 30),
                              child: Text(
                                context.tr('none'),
                                style: TextStyle(
                                  color: isDark ? Colors.white : AppColors.primary,
                                  fontSize: AppFonts.s14,
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: options.length,
                              separatorBuilder: (context, index) => Divider(
                                height: 1,
                                color: isDark
                                    ? const Color(0xFF2B3445)
                                    : const Color(0xFFE1E6F2),
                              ),
                              itemBuilder: (context, index) {
                                final item = options[index];
                                final isSelected = item.id == widget.initialId;
                                return ListTile(
                                  onTap: () => Navigator.of(context).pop(item),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  title: Text(
                                    item.label,
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.primary
                                          : (isDark ? Colors.white : Colors.black87),
                                      fontSize: AppFonts.s14,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: AppColors.primary,
                                          size: 20,
                                        )
                                      : null,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
