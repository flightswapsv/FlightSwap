import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_dropdown_field.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../data/datasources/auth_remote_data_source.dart';
import '../data/models/registration_options_model.dart';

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
  final _countryController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  List<RegistrationOption> _airlineOptions = const [];
  List<RegistrationOption> _planeTypeOptions = const [];
  List<RegistrationOption> _positionOptions = const [];

  RegistrationOption? _selectedAirline;
  RegistrationOption? _selectedPlaneType;
  RegistrationOption? _selectedPosition;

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
    _countryController.dispose();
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
          fallback: 'Could not load registration options',
        );
      });
    }
  }

  void _applyOptions(RegistrationOptionsData next) {
    final merged = RegistrationOptionsData(
      airlines: _airlineOptions,
      positions: _positionOptions,
      planeTypes: _planeTypeOptions,
    ).mergeWith(next);

    _airlineOptions = merged.airlines;
    _positionOptions = merged.positions;
    _planeTypeOptions = merged.planeTypes;
    _selectedAirline = _preserveSelection(_selectedAirline, _airlineOptions);
    _selectedPosition = _preserveSelection(_selectedPosition, _positionOptions);
    _selectedPlaneType = _preserveSelection(
      _selectedPlaneType,
      _planeTypeOptions,
    );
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
    final country = _countryController.text.trim();
    final airlineId = _selectedAirline?.id;
    final planeTypeId = _selectedPlaneType?.id;
    final positionId = _selectedPosition?.id;
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (_loadingOptions) {
      _showError('Registration options are still loading');
      return;
    }

    if (employeeId.isEmpty ||
        fullName.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        country.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showError('Please complete all required fields');
      return;
    }

    if (!_isValidEmail(email)) {
      _showError('Please enter a valid email address');
      return;
    }

    if (airlineId == null || planeTypeId == null || positionId == null) {
      _showError('Please select airline, plane type, and position');
      return;
    }

    if (password != confirmPassword) {
      _showError('Password and confirm password do not match');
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
      'plane_type_id': planeTypeId,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showInitialLoader =
        _loadingOptions &&
        _airlineOptions.isEmpty &&
        _planeTypeOptions.isEmpty &&
        _positionOptions.isEmpty;

    if (showInitialLoader) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Loading registration options...',
                  style: TextStyle(
                    color: isDark ? AppColors.darkText : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.otpRequired) {
              final route = ModalRoute.of(context);
              if (route != null && !route.isCurrent) return;

              showAppSuccessSnackBar(
                context,
                state.message ?? 'OTP sent successfully',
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
                state.message ?? 'Registration failed',
              );
            }
          },
          builder: (context, state) {
            final isLoading = state.status == AuthStatus.loading;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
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
                        Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: isDark
                              ? AppColors.darkText
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Sign In',
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark
                                ? AppColors.darkText
                                : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 80,
                      height: 80,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Sign Up',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w400,
                        color: isDark ? AppColors.darkText : AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),

                  CustomTextField(
                    controller: _employeeIdController,
                    hintText: 'Employee ID',
                    enabled: !isLoading,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _fullNameController,
                    hintText: 'Full name',
                    enabled: !isLoading,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _phoneController,
                    hintText: 'Phone number',
                    enabled: !isLoading,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _emailController,
                    hintText: 'Email',
                    enabled: !isLoading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),

                  CustomTextField(
                    controller: _countryController,
                    hintText: 'Country Base',
                    enabled: !isLoading,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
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
                        child: const Text('Retry'),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  AppDropdownField(
                    hintText: 'Airline',
                    items: _airlineOptions.map((item) => item.label).toList(),
                    value: _selectedAirline?.label,
                    enabled: !isLoading && _airlineOptions.isNotEmpty,
                    onChanged: (value) {
                      final selected = _findOption(_airlineOptions, value);
                      setState(() {
                        _selectedAirline = selected;
                        _selectedPlaneType = null;
                      });
                      if (selected != null) {
                        _loadRegistrationOptions(airlineId: selected.id);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  AppDropdownField(
                    hintText: 'Plane Type',
                    items: _planeTypeOptions.map((item) => item.label).toList(),
                    value: _selectedPlaneType?.label,
                    enabled:
                        !isLoading &&
                        !_refreshingPlaneTypes &&
                        _planeTypeOptions.isNotEmpty,
                    onChanged: (value) {
                      setState(() {
                        _selectedPlaneType = _findOption(
                          _planeTypeOptions,
                          value,
                        );
                      });
                    },
                  ),
                  const SizedBox(height: 12),

                  AppDropdownField(
                    hintText: 'Position',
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
                    hintText: 'Password',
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
                    hintText: 'Conform password',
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
                  const SizedBox(height: 12),
                  const SizedBox(height: 18),

                  CustomButton(
                    text: 'Register',
                    isLoading: isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
