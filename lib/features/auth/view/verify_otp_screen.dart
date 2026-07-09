import 'dart:async';
import 'package:crew_swap/core/theme/app_fonts.dart';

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
      textStyle: TextStyle(
        fontSize: AppFonts.s22,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : Colors.black,
      ),
      decoration: BoxDecoration(
        color: isDark 
            ? const Color(0xFF0F172A).withValues(alpha: 0.4) 
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : AppColors.lightFieldBorder,
          width: 1.2,
        ),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.primary, width: 1.8),
    );

    return Scaffold(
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              children: [
                const SizedBox(height: 6),

                Row(
                  children: [
                    InkWell(
                      onTap: isLoading
                          ? null
                          : () => context.go(RouteNames.login),
                      child: Row(
                        children: [
                          Icon(
                            Icons.arrow_back_ios_new,
                            size: 18,
                            color: isDark ? Colors.white : AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            context.tr('signIn'),
                            style: TextStyle(
                              fontSize: AppFonts.s16,
                              color: isDark ? Colors.white : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 44),

                Image.asset('assets/images/logo.png', width: 80, height: 80),

                const SizedBox(height: 38),

                Text(
                  context.tr('weSentVerificationCode'),
                  style: TextStyle(
                    fontSize: AppFonts.s18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.primary,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  context.tr('enterSecurityCodeSentTo'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFonts.s14,
                    color: isDark ? Colors.white : AppColors.primary,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  widget.target,
                  style: TextStyle(
                    fontSize: AppFonts.s16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : AppColors.primary,
                  ),
                ),

                const SizedBox(height: 28),

                if (hideOtpEntry) ...[
                  Text(
                    authState.message ??
                        context.tr('registrationCompletedPendingActivation'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFonts.s15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.primary,
                    ),
                  ),
                ] else ...[
                  Pinput(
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

                  const SizedBox(height: 40),

                  CustomButton(
                    text: context.tr('verify'),
                    isLoading: isLoading,
                    onPressed: onVerify,
                  ),

                  const SizedBox(height: 24),

                  Text(
                    context.tr('didntReceiveCode'),
                    style: TextStyle(
                      fontSize: AppFonts.s14,
                      color: isDark ? Colors.white : AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  GestureDetector(
                    onTap: (seconds == 0 && !isLoading)
                        ? () {
                            context.read<AuthCubit>().resendOtp();
                          }
                        : null,
                    child: Text(
                      seconds == 0
                          ? context.tr('resend')
                          : context.tr(
                              'resendWithTime',
                              {'time': timerText},
                            ),
                      style: TextStyle(
                        fontSize: AppFonts.s14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.primary,
                      ),
                    ),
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
