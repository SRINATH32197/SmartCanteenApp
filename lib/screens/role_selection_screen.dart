import 'package:flutter/material.dart';
import '../config/theme_config.dart';
import 'customer/login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;

    return Scaffold(
      backgroundColor: LuxuryTheme.pureWhite,
      body: Container(
        decoration: BoxDecoration(color: LuxuryTheme.pureWhite),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo Section
                  Container(
                    width: screenWidth * 0.3,
                    height: screenWidth * 0.3,
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: LuxuryTheme.pureWhite,
                      boxShadow: [
                        BoxShadow(
                          color: LuxuryTheme.ngpBlue.withValues(alpha: 0.1),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/ngp_logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 40),

                  Text(
                    'Select Your Profile',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: LuxuryTheme.pureBlack,
                      fontSize: screenWidth * 0.07,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Choose how you want to continue',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: LuxuryTheme.mediumGray,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Selection Cards
                  _buildRoleCard(
                    context,
                    title: 'Student Profile',
                    subtitle: 'Order food, view menu & history',
                    icon: Icons.person_outline,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const LoginScreen(initialRole: 'student'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildRoleCard(
                    context,
                    title: 'Admin Profile',
                    subtitle: 'Manage orders, inventory & staff',
                    icon: Icons.admin_panel_settings_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const LoginScreen(initialRole: 'admin'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: LuxuryTheme.pureWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: LuxuryTheme.lightBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LuxuryTheme.softBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: LuxuryTheme.ngpBlue, size: 32),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: LuxuryTheme.pureBlack,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: LuxuryTheme.mediumGray,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: LuxuryTheme.ngpBlue,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
