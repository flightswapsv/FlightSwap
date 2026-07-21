import 'package:flutter/material.dart';
import 'package:flight_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_dropdown_field.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../data/datasources/auth_remote_data_source.dart';
import '../data/models/registration_options_model.dart';
import '../widgets/auth_header.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.initialOptions});

  final RegistrationOptionsData? initialOptions;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _authRemoteDataSource = AuthRemoteDataSource();

  final _employeeIdController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  List<RegistrationOption> _airlineOptions = const [];
  List<RegistrationOption> _planeTypeOptions = const [];
  List<RegistrationOption> _positionOptions = const [];
  List<RegistrationOption> _airportOptions = const [];

  RegistrationOption? _selectedAirline;
  List<RegistrationOption> _selectedPlaneTypes = [];
  RegistrationOption? _selectedPosition;
  String? _selectedBase;

  bool _loadingOptions = true;
  bool _refreshingPlaneTypes = false;
  String? _optionsError;
  int _optionsRequestId = 0;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    final initialOptions = widget.initialOptions;
    if (initialOptions != null) {
      _applyOptions(initialOptions);
      _loadingOptions = false;
    } else {
      _loadRegistrationOptions();
    }
  }

  @override
  void dispose() {
    _employeeIdController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadRegistrationOptions({int? airlineId}) async {
    final isDependentRefresh = airlineId != null && _airlineOptions.isNotEmpty;
    final requestId = ++_optionsRequestId;

    setState(() {
      if (isDependentRefresh) {
        _refreshingPlaneTypes = true;
      } else {
        _loadingOptions = true;
      }
      _optionsError = null;
    });

    try {
      final options = await _authRemoteDataSource.getRegistrationOptions(
        airlineId: airlineId,
      );

      if (!mounted || requestId != _optionsRequestId) return;

      setState(() {
        _applyOptions(options);
        _loadingOptions = false;
        _refreshingPlaneTypes = false;
      });
    } catch (e) {
      if (!mounted || requestId != _optionsRequestId) return;
      setState(() {
        _loadingOptions = false;
        _refreshingPlaneTypes = false;
        _optionsError = errorMessageFrom(
          e,
          fallback: context.tr('couldNotLoadRegistrationOptions'),
        );
      });
    }
  }

  void _applyOptions(RegistrationOptionsData next) {
    final merged = RegistrationOptionsData(
      airlines: _airlineOptions,
      positions: _positionOptions,
      planeTypes: _planeTypeOptions,
      airports: _airportOptions,
    ).mergeWith(next);

    _airlineOptions = merged.airlines;
    _positionOptions = merged.positions;
    _planeTypeOptions = merged.planeTypes;
    _airportOptions = merged.airports;
    _selectedAirline = _preserveSelection(_selectedAirline, _airlineOptions);
    _selectedPosition = _preserveSelection(_selectedPosition, _positionOptions);
    _selectedPlaneTypes = _selectedPlaneTypes
        .map((p) => _preserveSelection(p, _planeTypeOptions))
        .whereType<RegistrationOption>()
        .toList();
  }

  RegistrationOption? _preserveSelection(
    RegistrationOption? current,
    List<RegistrationOption> options,
  ) {
    if (current == null) return null;
    for (final option in options) {
      if (option.id == current.id) return option;
    }
    return null;
  }

  RegistrationOption? _findOption(
    List<RegistrationOption> options,
    String? label,
  ) {
    if (label == null) return null;
    for (final option in options) {
      if (option.label == label) return option;
    }
    return null;
  }

  void _submit() {
    final employeeId = _employeeIdController.text.trim();
    final fullName = _fullNameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final country = _selectedBase ?? '';
    final airlineId = _selectedAirline?.id;
    final planeTypeIds = _selectedPlaneTypes.map((p) => p.id).toList();
    final positionId = _selectedPosition?.id;
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (_loadingOptions) {
      _showError(context.tr('registrationOptionsStillLoading'));
      return;
    }

    if (employeeId.isEmpty ||
        fullName.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        country.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showError(context.tr('pleaseCompleteAllRequiredFields'));
      return;
    }

    if (!_isValidEmail(email)) {
      _showError(context.tr('pleaseEnterValidEmailAddress'));
      return;
    }

    if (airlineId == null || planeTypeIds.isEmpty || positionId == null) {
      _showError(context.tr('pleaseSelectAirlinePlaneTypeAndPosition'));
      return;
    }

    if (password != confirmPassword) {
      _showError(context.tr('passwordAndConfirmPasswordDoNotMatch'));
      return;
    }

    if (password.length < 8) {
      _showError(context.tr('passwordMinLength'));
      return;
    }

    context.read<AuthCubit>().register({
      'employee_id': employeeId,
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'country_base': country,
      'password': password,
      'password_confirmation': confirmPassword,
      'airline_id': airlineId,
      'plane_type_ids': planeTypeIds,
      'position_id': positionId,
    });
  }

  void _showError(String message) {
    showAppErrorSnackBar(context, message);
  }

  bool _isValidEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }

  @override
  Widget build(BuildContext context) {
    final showInitialLoader =
        _loadingOptions &&
        _airlineOptions.isEmpty &&
        _planeTypeOptions.isEmpty &&
        _positionOptions.isEmpty &&
        _airportOptions.isEmpty;

    if (showInitialLoader) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  context.tr('loadingRegistrationOptions'),
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.otpRequired) {
              final route = ModalRoute.of(context);
              if (route != null && !route.isCurrent) return;

              showAppSuccessSnackBar(
                context,
                state.message ?? context.tr('otpSentSuccessfully'),
              );

              context.push(
                RouteNames.verifyOtp,
                extra: {
                  'email': _emailController.text.trim(),
                  'user_id': state.pendingUserId,
                },
              );
            }

            if (state.status == AuthStatus.error) {
              showAppErrorSnackBar(
                context,
                state.message ?? context.tr('registrationFailed'),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state.status == AuthStatus.loading;

            return AdaptiveBody(
              maxWidth: 560,
              child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: isLoading
                        ? null
                        : () => context.go(RouteNames.login),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          context.tr('signIn'),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Center(child: AuthHeader(compact: true)),
                  const SizedBox(height: 40),

                  CustomTextField(
                    controller: _employeeIdController,
                    hintText: context.tr('employeeId'),
                    enabled: !isLoading,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _fullNameController,
                    hintText: context.tr('fullName'),
                    enabled: !isLoading,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _phoneController,
                    hintText: 'Phone number (+966 5- --- ----)',
                    enabled: !isLoading,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _emailController,
                    hintText: context.tr('email'),
                    enabled: !isLoading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),

                  AppDropdownField(
                    hintText: context.tr('countryBase'),
                    items: _airportOptions.map((e) => e.label).toList(),
                    value: _selectedBase,
                    enabled: !isLoading,
                    onChanged: (value) {
                      setState(() {
                        _selectedBase = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),

                  if (_optionsError != null) ...[
                    Text(
                      _optionsError!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: isLoading
                            ? null
                            : () => _loadRegistrationOptions(),
                        child: Text(context.tr('retry')),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  AppDropdownField(
                    hintText: context.tr('airline'),
                    items: _airlineOptions.map((item) => item.label).toList(),
                    value: _selectedAirline?.label,
                    enabled: !isLoading && _airlineOptions.isNotEmpty,
                    onChanged: (value) {
                      final selected = _findOption(_airlineOptions, value);
                      setState(() {
                        _selectedAirline = selected;
                        _selectedPlaneTypes.clear();
                      });
                      if (selected != null) {
                        _loadRegistrationOptions(airlineId: selected.id);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  AppMultiDropdownField(
                    hintText: context.tr('planeType'),
                    items: _planeTypeOptions.map((item) => item.label).toList(),
                    values: _selectedPlaneTypes.map((e) => e.label).toList(),
                    enabled:
                        !isLoading &&
                        !_refreshingPlaneTypes &&
                        _planeTypeOptions.isNotEmpty,
                    onChanged: (values) {
                      setState(() {
                        _selectedPlaneTypes = values
                            .map((v) => _findOption(_planeTypeOptions, v))
                            .whereType<RegistrationOption>()
                            .toList();
                      });
                    },
                  ),
                  const SizedBox(height: 12),

                  AppDropdownField(
                    hintText: context.tr('position'),
                    items: _positionOptions.map((item) => item.label).toList(),
                    value: _selectedPosition?.label,
                    enabled: !isLoading && _positionOptions.isNotEmpty,
                    onChanged: (value) {
                      setState(() {
                        _selectedPosition = _findOption(
                          _positionOptions,
                          value,
                        );
                      });
                    },
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _passwordController,
                    hintText: context.tr('password'),
                    enabled: !isLoading,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _confirmPasswordController,
                    hintText: context.tr('confirmPassword'),
                    enabled: !isLoading,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: false, 
                          onChanged: (value) {},
                          side: const BorderSide(color: Colors.white, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'I accept the ',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {}, 
                        child: const Text(
                          'Privacy policy',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  CustomButton(
                    text: context.tr('register'),
                    isLoading: isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
              ),
            );
          },
        ),
      ),
    );
  }
}
