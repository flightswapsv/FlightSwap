import 'package:flutter/material.dart';
import '../widgets/app_bottom_nav.dart';
import 'home_screen.dart';
import 'communications_screen.dart';
import 'confirmation_screen.dart';
import 'profile_screen.dart';
import 'my_records_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  int bottomIndex = 4;

  @override
  Widget build(BuildContext context) {
    final appBarColor = Theme.of(context).colorScheme.primary;
    const line = Color(0xFFE6E6E6);
    const text = Color(0xFF1B2A41);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        centerTitle: true,
        title: const Text(
          "More",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          _row(
            title: "My Records",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyRecordsScreen()),
              );
            },
          ),
          const Divider(height: 1, color: line),
          _row(
            title: "Reports",
            onTap: () {},
          ),
          const Divider(height: 1, color: line),
          _row(
            title: "Settings",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          const Divider(height: 1, color: line),
          _row(
            title: "About App",
            onTap: () {},
          ),
          const Divider(height: 1, color: line),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: bottomIndex,
        onTap: (i) {
          if (i == 4) return;

          if (i == 0) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
            return;
          }
          if (i == 1) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
            return;
          }
          if (i == 2) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CommunicationsScreen()));
            return;
          }
          if (i == 3) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ConfirmationScreen()));
            return;
          }
        },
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