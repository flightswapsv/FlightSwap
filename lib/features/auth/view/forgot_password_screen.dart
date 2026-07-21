import 'package:flight_swap/core/router/route_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../data/repositories/auth_repository.dart';
import '../widgets/auth_header.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  int _step = 1; 
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    showAppErrorSnackBar(context, message);
  }

  void _showSuccess(String message) {
    showAppSuccessSnackBar(context, message);
  }

  Future<void> _submitEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final repo = context.read<AuthRepository>();
      await repo.forgotPassword(email);
      setState(() => _step = 2);
      _showSuccess(context.tr('otpSentSuccess')); 
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitToken() async {
    final email = _emailController.text.trim();
    final token = _tokenController.text.trim();
    if (token.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final repo = context.read<AuthRepository>();
      await repo.validateResetToken(email, token);
      setState(() => _step = 3);
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitReset() async {
    final email = _emailController.text.trim();
    final token = _tokenController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password.isEmpty || password != confirmPassword) {
      _showError(context.tr('passwordsDoNotMatch') == 'passwordsDoNotMatch' ? 'Passwords do not match' : context.tr('passwordsDoNotMatch'));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final repo = context.read<AuthRepository>();
      await repo.resetPassword(
        email: email,
        token: token,
        password: password,
        passwordConfirmation: confirmPassword,
      );
      _showSuccess('Password reset successfully');
      if (mounted) context.pop();
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => context.pop(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.white),
                      const SizedBox(width: 4),
                      const Text(
                        'Sign in',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Center(child: AuthHeader()),
              const SizedBox(height: 56),
              if (_step == 1) ...[
                CustomTextField(
                  controller: _emailController,
                  keyboardType: TextInputType.phone,
                  hintText: 'Phone number (+966 5- --- ----)',
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  onPressed: _isLoading ? null : _submitEmail,
                  isLoading: _isLoading,
                  text: 'Send code',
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
                      onTap: () => context.go(RouteNames.register),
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
              ] else if (_step == 2) ...[
                Text(
                  'Enter the token sent to ${_emailController.text}.',
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                CustomTextField(
                  controller: _tokenController,
                  hintText: 'Reset Token',
                  prefixIcon: const Icon(Icons.key),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  onPressed: _isLoading ? null : _submitToken,
                  isLoading: _isLoading,
                  text: 'Verify Token',
                ),
              ] else if (_step == 3) ...[
                const Text(
                  'Enter your new password.',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                CustomTextField(
                  controller: _passwordController,
                  obscureText: true,
                  hintText: context.tr('password'),
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  hintText: context.tr('confirmPassword') == 'confirmPassword' ? 'Confirm Password' : context.tr('confirmPassword'),
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  onPressed: _isLoading ? null : _submitReset,
                  isLoading: _isLoading,
                  text: 'Reset Password',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
