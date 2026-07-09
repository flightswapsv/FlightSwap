import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      Scaffold(backgroundColor: Colors.transparent, body: Center(child: Text(context.tr('notifications'))));
}
