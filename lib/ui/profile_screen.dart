import 'package:flutter/material.dart';
import 'package:future/ui/communications_screen.dart';
import 'package:future/ui/home_screen.dart';
import 'package:future/widgets/app_bottom_nav.dart';

import 'confirmation_screen.dart';
import 'more_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _navIndex = 0;

  void _handleNavTap(int index) {
    setState(() => _navIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF3C5A86);
    const textDark = Color(0xFF1E2432);
    const textMuted = Color(0xFF5F6B7A);
    const cardBg = Color(0xFFE9EDF2);
    const divider = Color(0xFFD7DDE6);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: blue,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const CircleAvatar(
                        radius: 46,
                        backgroundColor: blue,
                        child: Text(
                          'Y',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: const Icon(Icons.edit, color: Colors.white, size: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Yousef Mohammed Samkari',
                          style: TextStyle(
                            color: textDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Text(
                              'Flight Attendant',
                              style: TextStyle(
                                color: textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 10),
                            _StatusChip(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: const [
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      title: 'Base Airport',
                      value: 'JFK',
                      trailing: Icons.edit_outlined,
                    ),
                    _DividerLine(),
                    _InfoRow(
                      icon: Icons.badge_outlined,
                      title: 'Employee.ID',
                      value: '80890',
                      trailing: Icons.edit_outlined,
                    ),
                    _DividerLine(),
                    _InfoRow(
                      icon: Icons.apartment_outlined,
                      title: 'Company',
                      value: 'Saudi Arabian Air line',
                      trailing: Icons.edit_outlined,
                    ),
                    _DividerLine(),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      title: 'Phone',
                      value: '+966537149858',
                      trailing: Icons.edit_outlined,
                    ),
                    _DividerLine(),
                    _InfoRow(
                      icon: Icons.remove_red_eye_outlined,
                      title: 'Profile Visibility',
                      value: '',
                      trailing: Icons.visibility_off_outlined,
                    ),
                    _DividerLine(),
                    _InfoRow(
                      icon: Icons.phone_iphone_outlined,
                      title: 'Phone Visibility',
                      value: '',
                      trailing: Icons.visibility_outlined,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.logout, color: Color(0xFFD94B4B)),
                  label: const Text(
                    'Log out',
                    style: TextStyle(
                      color: Color(0xFFD94B4B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFD94B4B), width: 1.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _navIndex,
        onTap: (i) {
          if (i == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const HomeScreen(),
              ),
            );
          } else if (i == 2) {

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const CommunicationsScreen(),
              ),
            );
          }  else if (i == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ConfirmationScreen(),
              ),
            );
          } else if (i == 4) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MoreScreen()),
            );
            return;
          } else {
            setState(() => _navIndex = i);
          }
        },
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  const _DividerLine();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, thickness: 1, color: Color(0xFFD7DDE6));
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final IconData trailing;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.trailing,
  });

  static const blue = Color(0xFF3C5A86);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: blue, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: blue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text(
                  value,
                  style: const TextStyle(
                    color: blue,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            Icon(trailing, color: blue, size: 22),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF6E7E7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.sentiment_dissatisfied, color: Color(0xFFD94B4B), size: 16),
          SizedBox(width: 6),
          Text(
            'Not Active',
            style: TextStyle(
              color: Color(0xFFD94B4B),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}