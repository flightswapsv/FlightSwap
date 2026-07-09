import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/data/models/registration_options_model.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../data/datasources/profile_remote_data_source.dart';
import '../data/repositories/profile_repository.dart';
import 'profile_screen.dart'; 

class FlyInfoScreen extends StatelessWidget {
  const FlyInfoScreen({super.key});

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
      child: const _FlyInfoPage(),
    );
  }
}

class _FlyInfoPage extends StatelessWidget {
  const _FlyInfoPage();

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

          return _FlyInfoView(user: user, state: state);
        },
      ),
    );
  }
}

class _FlyInfoView extends StatefulWidget {
  const _FlyInfoView({required this.user, required this.state});

  final UserModel? user;
  final ProfileState state;

  @override
  State<_FlyInfoView> createState() => _FlyInfoViewState();
}

class _FlyInfoViewState extends State<_FlyInfoView> {
  static const List<String> _baseAirportOptions = [
    'JED', 'RUH', 'DMM', 'MED', 'ABT', 'TIF', 'GIZ', 'HAS', 'EAM', 'AJF', 'ELQ', 'ULH', 'AHB', 'TUU', 'NUM',
  ];

  late final TextEditingController _baseController;
  late final TextEditingController _employeeIdController;
  late final TextEditingController _companyController;
  late final TextEditingController _positionController;
  late final TextEditingController _planeTypeController;

  @override
  void initState() {
    super.initState();
    _baseController = TextEditingController();
    _employeeIdController = TextEditingController();
    _companyController = TextEditingController();
    _positionController = TextEditingController();
    _planeTypeController = TextEditingController();
    _syncControllers(widget.user);
  }

  @override
  void didUpdateWidget(covariant _FlyInfoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      _syncControllers(widget.user);
    }
  }

  void _syncControllers(UserModel? user) {
    _baseController.text = user?.countryBase ?? '';
    _employeeIdController.text = user?.employeeId ?? '';
    _companyController.text = user?.airlineName ?? '';
    _positionController.text = user?.positionName ?? '';
    _planeTypeController.text = user?.planeTypeName ?? '';
  }

  @override
  void dispose() {
    _baseController.dispose();
    _employeeIdController.dispose();
    _companyController.dispose();
    _positionController.dispose();
    _planeTypeController.dispose();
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

  Future<void> _pickBaseAirport() async {
    if (_isSaving('country_base')) return;

    final options = widget.state.registrationOptions.airports
        .map((e) => e.label)
        .toList();

    final selected = await showDialog<String>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => BaseAirportPickerDialog(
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
      builder: (_) => OptionsPickerDialog(
        title: context.tr('company'),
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
      builder: (_) => OptionsPickerDialog(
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
      builder: (_) => OptionsPickerDialog(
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
                    _buildAvatarHeader(user),
                    const SizedBox(height: 32),
                    // Base row
                    _FigmaFlyRow(
                      text: 'Base : ${_baseController.text}',
                      isSaving: _isSaving('country_base'),
                      onTap: _pickBaseAirport,
                    ),
                    const SizedBox(height: 16),
                    // Employee ID row
                    _FigmaFlyRow(
                      text: 'Employee ID : ${_employeeIdController.text}',
                      isSaving: _isSaving('employee_id'),
                      onTap: () {
                        if (_isEditing('employee_id')) {
                          _saveField('employee_id', _employeeIdController);
                        } else {
                          _toggleEditing('employee_id');
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    // Company row
                    _FigmaFlyRow(
                      text: 'Company : ${_companyController.text}',
                      isSaving: _isSaving('airline_id'),
                      onTap: _pickAirline,
                    ),
                    const SizedBox(height: 16),
                    // Aircraft row
                    _FigmaFlyRow(
                      text: 'Aircraft : ${_planeTypeController.text}',
                      isSaving: _isSaving('plane_type_id'),
                      onTap: _pickPlaneType,
                    ),
                    const SizedBox(height: 16),
                    // Position row
                    _FigmaFlyRow(
                      text: 'Position : ${_positionController.text}',
                      isSaving: _isSaving('position_id'),
                      onTap: _pickPosition,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildAvatarHeader(UserModel user) {
    final provider = _resolveAvatarProvider(null, user.profileImageUrl);
    return Center(
      child: Container(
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

/// A fly info row matching Figma: "Label : Value" text on left, edit icon on right
class _FigmaFlyRow extends StatelessWidget {
  const _FigmaFlyRow({
    required this.text,
    required this.isSaving,
    required this.onTap,
  });

  final String text;
  final bool isSaving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isSaving ? null : onTap,
      child: Container(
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
            if (isSaving)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            else
              const Icon(Icons.edit_outlined, color: Colors.white54, size: 22),
          ],
        ),
      ),
    );
  }
}
