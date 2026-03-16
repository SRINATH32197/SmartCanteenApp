import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/luxury_components.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final userName = authProvider.userName ?? 'Guest';
    final userId = authProvider.userId ?? 'N/A';

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: screenHeight * 0.03,
                ),
                decoration: BoxDecoration(
                  gradient: LuxuryTheme.blueGradient,
                  boxShadow: LuxuryTheme.softShadow,
                ),
                child: Column(
                  children: [
                    // Profile Avatar
                    Container(
                      width: screenWidth * 0.25,
                      height: screenWidth * 0.25,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: LuxuryTheme.softBlue,
                        border: Border.all(
                          color: LuxuryTheme.pureWhite,
                          width: 3,
                        ),
                      ),
                      child: Icon(
                        Icons.person,
                        size: screenWidth * 0.12,
                        color: LuxuryTheme.ngpBlue,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // User Name
                    Text(
                      userName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LuxuryTheme.pureWhite,
                        fontSize: screenWidth * 0.06,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // User ID
                    Text(
                      'ID: $userId',
                      style: const TextStyle(
                        color: LuxuryTheme.darkGray,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Email
                    if (user?.email != null)
                      Text(
                        user!.email,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: LuxuryTheme.darkGray,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Account Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Account',
                      style: TextStyle(
                        color: LuxuryTheme.mediumGray,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildMenuItem(
                      icon: Icons.person_outline,
                      title: 'Edit Profile',
                      onTap: () {
                        _showComingSoonDialog(context, 'Edit Profile');
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.location_on_outlined,
                      title: 'Saved Addresses',
                      onTap: () {
                        _showComingSoonDialog(context, 'Saved Addresses');
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.payment_outlined,
                      title: 'Payment Methods',
                      onTap: () {
                        _showComingSoonDialog(context, 'Payment Methods');
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Preferences Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Preferences',
                      style: TextStyle(
                        color: LuxuryTheme.mediumGray,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildMenuItem(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      onTap: () {
                        _showComingSoonDialog(context, 'Notifications');
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.language_outlined,
                      title: 'Language',
                      subtitle: 'English',
                      onTap: () {
                        _showComingSoonDialog(context, 'Language Settings');
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.dark_mode_outlined,
                      title: 'Theme',
                      subtitle: 'Dark',
                      onTap: () {
                        _showComingSoonDialog(context, 'Theme Settings');
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Support Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Support',
                      style: TextStyle(
                        color: LuxuryTheme.mediumGray,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildMenuItem(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      onTap: () {
                        _showComingSoonDialog(context, 'Help & Support');
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.info_outline,
                      title: 'About',
                      onTap: () {
                        _showAboutDialog(context);
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      onTap: () {
                        _showComingSoonDialog(context, 'Privacy Policy');
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Logout Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _handleLogout(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LuxuryTheme.error,
                      foregroundColor: LuxuryTheme.pureBlack,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          LuxuryTheme.radiusS,
                        ),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout),
                        SizedBox(width: 8),
                        Text(
                          'Logout',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Version Info
              const Text(
                'Version 1.0.0',
                style: TextStyle(color: LuxuryTheme.mediumGray, fontSize: 12),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: DarkCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(icon, color: LuxuryTheme.ngpBlue, size: 24),
          title: Text(
            title,
            style: const TextStyle(color: LuxuryTheme.pureBlack, fontSize: 16),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle,
                  style: const TextStyle(
                    color: LuxuryTheme.mediumGray,
                    fontSize: 12,
                  ),
                )
              : null,
          trailing: const Icon(
            Icons.chevron_right,
            color: LuxuryTheme.mediumGray,
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LuxuryTheme.pureWhite,
        title: const Text(
          'Logout',
          style: TextStyle(color: LuxuryTheme.pureBlack),
        ),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: LuxuryTheme.mediumGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: LuxuryTheme.lightGray),
            ),
          ),
          TextButton(
            onPressed: () {
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              authProvider.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: LuxuryTheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoonDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LuxuryTheme.pureWhite,
        title: const Text(
          'Coming Soon',
          style: TextStyle(color: LuxuryTheme.pureBlack),
        ),
        content: Text(
          '$feature feature will be available soon!',
          style: const TextStyle(color: LuxuryTheme.lightGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(color: LuxuryTheme.vibrantGold),
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LuxuryTheme.pureWhite,
        title: const Text(
          'About',
          style: TextStyle(color: LuxuryTheme.pureBlack),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Food Ordering App',
              style: TextStyle(
                color: LuxuryTheme.vibrantGold,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Version 1.0.0',
              style: TextStyle(color: LuxuryTheme.lightGray),
            ),
            SizedBox(height: 16),
            Text(
              'A premium food ordering application with a luxury dark theme.',
              style: TextStyle(color: LuxuryTheme.lightGray),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: LuxuryTheme.vibrantGold),
            ),
          ),
        ],
      ),
    );
  }
}
