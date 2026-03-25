import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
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
  late final TextEditingController _baseController;
  late final TextEditingController _employeeIdController;
  late final TextEditingController _companyController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _baseController = TextEditingController();
    _employeeIdController = TextEditingController();
    _companyController = TextEditingController();
    _phoneController = TextEditingController();
    _syncControllers(widget.user);
  }

  @override
  void didUpdateWidget(covariant _ProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      _syncControllers(widget.user);
    }
  }

  void _syncControllers(UserModel? user) {
    _baseController.text = user?.countryBase ?? '';
    _employeeIdController.text = user?.employeeId ?? '';
    _companyController.text = user?.airlineId?.toString() ?? '';
    _phoneController.text = user?.phone ?? '';
  }

  @override
  void dispose() {
    _baseController.dispose();
    _employeeIdController.dispose();
    _companyController.dispose();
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
        child: user == null
            ? const Center(child: Text('No profile data available'))
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                child: Column(
                  children: [
                    Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _HeaderSection(user: user, isDark: isDark),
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
                          _ProfileEditableRow(
                            label: 'Base Airport',
                            fieldKey: 'country_base',
                            controller: _baseController,
                            icon: Icons.location_on_outlined,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: dividerColor,
                            isEditing: _isEditing('country_base'),
                            isSaving: _isSaving('country_base'),
                            onEdit: () => _toggleEditing('country_base'),
                            onSave: () =>
                                _saveField('country_base', _baseController),
                          ),
                          _ProfileEditableRow(
                            label: 'Employee.ID',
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
                          _ProfileEditableRow(
                            label: 'Company',
                            fieldKey: 'airline_id',
                            controller: _companyController,
                            icon: Icons.airlines_outlined,
                            iconColor: iconColor,
                            labelColor: mainTextColor,
                            valueColor: valueTextColor,
                            dividerColor: dividerColor,
                            isEditing: _isEditing('airline_id'),
                            isSaving: _isSaving('airline_id'),
                            onEdit: () => _toggleEditing('airline_id'),
                            onSave: () =>
                                _saveField('airline_id', _companyController),
                          ),
                          _ProfileEditableRow(
                            label: 'Phone',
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
                            label: 'Profile Visibility',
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
                            label: 'Phone Visibility',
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
                          isLoggingOut ? 'Loading...' : 'Log out',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.user, required this.isDark});

  final UserModel user;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : AppColors.primary;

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
              child: Text(
                _initial(user.fullName),
                style: const TextStyle(
                  fontSize: 50,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFECECEC),
                ),
              ),
            ),
            Positioned(
              right: -2,
              bottom: -2,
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
                child: const Icon(
                  Icons.edit_outlined,
                  color: Colors.white,
                  size: 17,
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
                  user.fullName.isEmpty ? 'Unknown User' : user.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Flight Attendant',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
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
                        color: const Color(
                          0xFFF6D7D7,
                        ).withOpacity(isDark ? 0.18 : 1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.sentiment_dissatisfied_outlined,
                            color: Color(0xFFB46D6D),
                            size: 15,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Not Active',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFB46D6D),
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
}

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
                fontSize: 14,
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
                  fontSize: 13,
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
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: labelColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: isEditing
                ? TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    autofocus: true,
                    textAlign: TextAlign.end,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => onSave(),
                    style: TextStyle(
                      fontSize: 13,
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
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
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
