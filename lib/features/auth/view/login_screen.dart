import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../data/datasources/auth_remote_data_source.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _authRemoteDataSource = AuthRemoteDataSource();

  bool obscurePassword = true;
  bool _openingRegister = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthCubit>().login(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );
  }

  Future<void> _openRegister() async {
    setState(() => _openingRegister = true);

    try {
      final options = await _authRemoteDataSource.getRegistrationOptions();
      if (!mounted) return;
      context.go(RouteNames.register, extra: options);
    } catch (e) {
      if (!mounted) return;
      showAppErrorSnackBar(
        context,
        errorMessageFrom(
          e,
          fallback: context.tr('couldNotOpenRegistrationRightNow'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _openingRegister = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.authenticated) {
              context.go(RouteNames.flight);
            }

            if (state.status == AuthStatus.error) {
              showAppErrorSnackBar(
                context,
                state.message ?? context.tr('loginFailed'),
              );
            }
          },
          builder: (context, state) {
            final isAuthLoading = state.status == AuthStatus.loading;
            final isBusy = isAuthLoading || _openingRegister;

            return Center(
              child: AdaptiveBody(
                maxWidth: 480,
                child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: 80,
                      height: 80,
                    ),
                    const SizedBox(height: 28),
                    Text(
                      context.tr('appName'),
                      style: TextStyle(
                        fontSize: AppFonts.s34,
                        fontWeight: FontWeight.w400,
                        color: isDark ? AppColors.darkText : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 42),
                    CustomTextField(
                      controller: emailController,
                      hintText: context.tr('email'),
                      enabled: !isBusy,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: const Icon(Icons.mail_outline),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: passwordController,
                      hintText: context.tr('password'),
                      enabled: !isBusy,
                      obscureText: obscurePassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: isBusy ? null : _submit,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: isBusy
                            ? null
                            : () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: context.tr('signIn'),
                      isLoading: isAuthLoading,
                      onPressed: isBusy ? null : _submit,
                    ),
                    const SizedBox(height: 42),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${context.tr('dontHaveAccount')} ',
                          style: TextStyle(
                            fontSize: AppFonts.s14,
                            color: isDark
                                ? AppColors.darkText
                                : AppColors.primary,
                          ),
                        ),
                        GestureDetector(
                          onTap: isBusy ? null : _openRegister,
                          child: Text(
                            context.tr('createAccount'),
                            style: TextStyle(
                              fontSize: AppFonts.s14,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              decorationColor: isDark ? AppColors.darkText : AppColors.primary,
                              color: isDark
                                  ? AppColors.darkText
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_openingRegister) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            context.tr('preparingRegistration'),
                            style: TextStyle(
                              fontSize: AppFonts.s13,
                              color: isDark
                                  ? AppColors.darkText
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              ),
            );
          },
        ),
      ),
    );
  }
}
