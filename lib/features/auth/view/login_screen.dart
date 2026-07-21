import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../data/datasources/auth_remote_data_source.dart';
import '../widgets/auth_header.dart';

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
  bool _rememberMe = false;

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
    return Scaffold(
      backgroundColor: Colors.transparent,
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
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    if (state.status == AuthStatus.error &&
                        (state.message ?? '').isNotEmpty)
                      AuthErrorBanner(message: state.message!),
                    const AuthHeader(),
                    const SizedBox(height: 56),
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
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() => _rememberMe = !_rememberMe);
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: _rememberMe,
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _rememberMe = value);
                                    }
                                  },
                                  side: const BorderSide(color: Colors.white, width: 1.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Remember',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFE3E3E3),
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: isBusy ? null : () => context.push(RouteNames.forgotPassword),
                          child: const Text(
                            'Forget password ?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 42),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an Account? ",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        GestureDetector(
                          onTap: isBusy ? null : _openRegister,
                          child: const Text(
                            'Create Account',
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
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Need help? ",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            context.push(RouteNames.moreSupport);
                          },
                          child: const Text(
                            'Support',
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
                    if (_openingRegister) ...[
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            context.tr('preparingRegistration'),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 40),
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
