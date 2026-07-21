import 'dart:async';
import 'package:flight_swap/core/theme/app_fonts.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_header.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key, required this.target});

  final String target;

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final otpController = TextEditingController();

  int seconds = 93;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    timer?.cancel();
    otpController.dispose();
    super.dispose();
  }

  void startTimer() {
    timer?.cancel();
    setState(() {
      seconds = 93;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds <= 0) {
        t.cancel();
      } else {
        setState(() {
          seconds--;
        });
      }
    });
  }

  String get timerText {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  void onVerify() {
    final otp = otpController.text.trim();

    if (otp.length != 6) {
      showAppErrorSnackBar(context, context.tr('pleaseEnter6DigitCode'));
      return;
    }

    context.read<AuthCubit>().verifyOtp(otp);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = context.watch<AuthCubit>().state;
    final isLoading = authState.status == AuthStatus.loading;
    final hideOtpEntry = authState.status == AuthStatus.activationPending;

    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
        fontSize: AppFonts.s22,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1E283E).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF3B78E7), width: 1),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.authenticated) {
              context.go(RouteNames.flight);
            } else if (state.status == AuthStatus.unauthenticated &&
                state.message == 'OTP verified') {
              context.go(RouteNames.login);
            }

            if (state.status == AuthStatus.otpRequired &&
                state.message != null) {
              startTimer();
              showAppSuccessSnackBar(context, state.message!);
            } else if (state.status == AuthStatus.activationPending &&
                state.message != null) {
              timer?.cancel();
              showAppSuccessSnackBar(context, state.message!);
            } else if (state.status == AuthStatus.error) {
              showAppErrorSnackBar(
                context,
                state.message ?? context.tr('otpVerificationFailed'),
              );
            }
          },
          child: AdaptiveBody(
            maxWidth: 480,
            child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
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
                ),

                const SizedBox(height: 40),
                const Center(child: AuthHeader(compact: true)),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    'We just sent an SMS',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Center(
                  child: Text(
                    'Enter the security code we sent to\n${widget.target}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 48),

                if (hideOtpEntry) ...[
                  Text(
                    authState.message ??
                        context.tr('registrationCompletedPendingActivation'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: AppFonts.s15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ] else ...[
                  Center(
                    child: Pinput(
                      controller: otpController,
                      length: 6,
                      autofocus: true,
                      enabled: !isLoading,
                      keyboardType: TextInputType.number,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      onCompleted: (_) => onVerify(),
                    ),
                  ),

                  const SizedBox(height: 40),

                  CustomButton(
                    text: context.tr('verify'),
                    isLoading: isLoading,
                    onPressed: onVerify,
                  ),

                  const SizedBox(height: 42),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Didn\'t receive code? ',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      GestureDetector(
                        onTap: (seconds == 0 && !isLoading)
                            ? () {
                                context.read<AuthCubit>().resendOtp();
                              }
                            : null,
                        child: Text(
                          seconds == 0
                              ? 'Resend'
                              : 'Resend - $timerText',
                          style: const TextStyle(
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
                ],
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }
}
