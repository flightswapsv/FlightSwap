import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';

class CrewScreen extends StatelessWidget {
  const CrewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07101E),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.favorite), // Uses the same tab enum for now
      body: SafeArea(
        child: AdaptiveBody(
          maxWidth: 540,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 24),
                // Search Bar
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Icon(Icons.search, color: Colors.white.withValues(alpha: 0.5), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Employee id',
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.only(bottom: 12),
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.all(4),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Search',
                          style: TextStyle(
                            color: Color(0xFF2F6FD8),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // Friends List
                Expanded(
                  child: ListView(
                    children: [
                      _buildCrewItem('Ahmed Noor', isFriend: true),
                      _buildCrewItem('Ahmed Noor', isFriend: true),
                      _buildCrewItem('Ahmed Noor', isFriend: true),
                      
                      // Divider
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.15))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'Not friend',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.15))),
                          ],
                        ),
                      ),
                      
                      // Not Friends List
                      _buildCrewItem('Ahmed Noor', isFriend: false),
                      _buildCrewItem('Ahmed Noor', isFriend: false),
                      _buildCrewItem('Ahmed Noor', isFriend: false),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrewItem(String name, {required bool isFriend}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFriend ? const Color(0xFF3B78E7) : Colors.white.withValues(alpha: 0.15), 
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.person_outline, color: const Color(0xFF2ECA7F), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Icon(Icons.more_vert, color: Colors.white, size: 20),
        ],
      ),
    );
  }
}
