import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(context.tr('forgotPassword'))));
}
