import 'package:flutter/material.dart';
import '../config/theme_config.dart';
import 'role_selection_screen.dart';

/// Luxury Splash Screen - Matches Reference Design
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToRoleSelection();
  }

  void _navigateToRoleSelection() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;

    return Scaffold(
      backgroundColor: LuxuryTheme.pureWhite,
      body: Container(
        decoration: BoxDecoration(color: LuxuryTheme.pureWhite),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Institutional Logo
              Container(
                width: screenWidth * 0.45,
                height: screenWidth * 0.45,
                padding: EdgeInsets.all(screenWidth * 0.06),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: LuxuryTheme.pureWhite,
                  boxShadow: [
                    BoxShadow(
                      color: LuxuryTheme.ngpBlue.withValues(alpha: 0.1),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/ngp_logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 32),

              // App Name
              Text(
                'Dr.NGP Smart Canteen',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: screenWidth * 0.08,
                  fontWeight: FontWeight.bold,
                  color: LuxuryTheme.ngpBlue,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),

              // Tagline
              Text(
                'Smart Institutional Dining',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: LuxuryTheme.mediumGray,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
