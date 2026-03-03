import 'package:flutter/material.dart';

import '../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appBarColor = Theme.of(context).colorScheme.primary;
    const line = Color(0xFFE6E6E6);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Settings",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          _row(title: "Language", onTap: () {}),
          const Divider(height: 1, color: line),
          _row(title: "Mode", onTap: () {
            themeController.toggle();
          }),
          const Divider(height: 1, color: line),
          _row(title: "About App", onTap: () {}),
          const Divider(height: 1, color: line),
        ],
      ),
    );
  }

  Widget _row({required String title, required VoidCallback onTap}) {
    const text = Color(0xFF1B2A41);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: text, fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(Icons.chevron_right, color: text),
          ],
        ),
      ),
    );
  }
}