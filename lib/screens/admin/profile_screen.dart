import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_logger.dart';
import '../splash_screen.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final authProvider = Provider.of<AuthProvider>(context);
    final adminLogger = Provider.of<AdminLogger>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(screenWidth * 0.06),
          child: Column(
            children: [
              // Profile Header
              Center(
                child: Column(
                  children: [
                    Container(
                      width: screenWidth * 0.25,
                      height: screenWidth * 0.25,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LuxuryTheme.goldGradient,
                        boxShadow: [
                          BoxShadow(
                            color: LuxuryTheme.vibrantGold.withValues(
                              alpha: 0.3,
                            ),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.admin_panel_settings,
                        size: screenWidth * 0.12,
                        color: LuxuryTheme.pureBlack,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.name ?? 'Admin',
                      style: TextStyle(
                        color: LuxuryTheme.pureBlack,
                        fontSize: screenWidth * 0.06,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      'System Administrator',
                      style: TextStyle(
                        color: LuxuryTheme.vibrantGold.withValues(alpha: 0.8),
                        fontSize: screenWidth * 0.035,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Info Section
              _buildProfileItem(
                Icons.badge_outlined,
                'Employee ID',
                user?.userId ?? 'N/A',
              ),
              _buildProfileItem(
                Icons.phone_outlined,
                'Contact',
                user?.phone ?? 'N/A',
              ),
              const SizedBox(height: 24),

              // Admin Stats/Quick Info
              Row(
                children: [
                  Expanded(
                    child: _buildSmallStatCard(
                      'Actions Logged',
                      adminLogger.getAllActions().length.toString(),
                      Icons.history,
                      screenWidth,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildSmallStatCard(
                      'System Status',
                      'Active',
                      Icons.security,
                      screenWidth,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Settings/Actions
              _buildActionTile(
                Icons.settings_outlined,
                'System Settings',
                () {},
              ),
              _buildActionTile(Icons.security_outlined, 'Security Logs', () {}),
              _buildActionTile(
                Icons.logout,
                'Sign Out',
                () => _handleLogout(context, authProvider),
                isDestructive: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: LuxuryTheme.vibrantGold, size: 20),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: LuxuryTheme.lightGray,
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: LuxuryTheme.pureBlack,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallStatCard(
    String label,
    String value,
    IconData icon,
    double screenWidth,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuxuryTheme.pureWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LuxuryTheme.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: LuxuryTheme.ngpBlue, size: screenWidth * 0.06),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: LuxuryTheme.pureBlack,
              fontSize: screenWidth * 0.045,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: LuxuryTheme.mediumGray,
              fontSize: screenWidth * 0.03,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    final color = isDestructive ? LuxuryTheme.error : LuxuryTheme.white;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: LuxuryTheme.darkBorder),
        ),
        tileColor: LuxuryTheme.darkGray.withValues(alpha: 0.5),
        leading: Icon(icon, color: color),
        title: Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w500),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: color.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  void _handleLogout(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LuxuryTheme.pureWhite,
        title: const Text(
          'Logout',
          style: TextStyle(color: LuxuryTheme.pureBlack),
        ),
        content: const Text('Confirm logout from system?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              authProvider.logout();
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SplashScreen()),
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
}
