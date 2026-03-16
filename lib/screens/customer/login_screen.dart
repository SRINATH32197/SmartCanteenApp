import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/theme_config.dart';
import '../../widgets/luxury_components.dart';
import 'main_navigation_screen.dart';
import '../admin/admin_navigation_screen.dart';

/// Luxury Login Screen - Matches Reference Design
class LoginScreen extends StatefulWidget {
  final String? initialRole;
  const LoginScreen({super.key, this.initialRole});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _collegeIdController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialRole == 'admin') {
      _collegeIdController.text = 'admin001';
      _passwordController.text = 'admin123';
    } else if (widget.initialRole == 'student') {
      _collegeIdController.text = '22sd112';
      _passwordController.text = 'sTudent123';
    }
  }

  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _collegeIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.loginWithCollegeId(
      _collegeIdController.text.trim(),
      _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      final targetScreen = authProvider.isAdmin
          ? const AdminNavigationScreen()
          : const MainNavigationScreen();

      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => targetScreen));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Login failed'),
          backgroundColor: LuxuryTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    return Scaffold(
      backgroundColor: LuxuryTheme.pureWhite,
      body: Container(
        decoration: BoxDecoration(color: LuxuryTheme.backgroundGray),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Container(
                      width: screenWidth * 0.3,
                      height: screenWidth * 0.3,
                      padding: EdgeInsets.all(screenWidth * 0.04),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: LuxuryTheme.pureWhite,
                        boxShadow: LuxuryTheme.softShadow,
                      ),
                      child: Image.asset(
                        'assets/images/ngp_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.04),

                    // Title
                    Text(
                      'Dr.NGP Smart Canteen',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: screenWidth * 0.07,
                        fontWeight: FontWeight.bold,
                        color: LuxuryTheme.ngpBlue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Institutional Ordering Platform',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: LuxuryTheme.mediumGray,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.05),

                    // Login Card
                    DarkCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          // College ID Field
                          DarkTextField(
                            label: 'College ID',
                            hint: 'Enter your college ID',
                            controller: _collegeIdController,
                            keyboardType: TextInputType.text,
                            prefixIcon: const Icon(
                              Icons.person_outline,
                              color: LuxuryTheme.ngpBlue,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your college ID';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Password Field
                          DarkTextField(
                            label: 'Password',
                            hint: 'Enter your password',
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: LuxuryTheme.ngpBlue,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: LuxuryTheme.lightGray,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 32),

                          // Login Button
                          GoldButton(
                            text: 'LOGIN',
                            onPressed: _handleLogin,
                            isLoading: _isLoading,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Demo Credentials
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: LuxuryTheme.softBlue,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: LuxuryTheme.lightBorder),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            'Demo Credentials',
                            style: TextStyle(
                              color: LuxuryTheme.ngpBlue,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Student: 22sd112 / sTudent123',
                            style: TextStyle(
                              color: LuxuryTheme.mediumGray,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            'Admin: admin001 / admin123',
                            style: TextStyle(
                              color: LuxuryTheme.mediumGray,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
