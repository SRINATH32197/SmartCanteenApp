import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/order_provider.dart';
import 'order_success_screen.dart';

class PaymentVerificationScreen extends StatefulWidget {
  const PaymentVerificationScreen({super.key});

  @override
  State<PaymentVerificationScreen> createState() =>
      _PaymentVerificationScreenState();
}

class _PaymentVerificationScreenState extends State<PaymentVerificationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _controller.forward();

    // Auto navigate after showing success
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OrderSuccessScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final payment = orderProvider.currentPayment;

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Check Icon
            ScaleTransition(
              scale: _scaleAnimation,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LuxuryTheme.goldGradient,
                  shape: BoxShape.circle,
                  boxShadow: LuxuryTheme.goldGlow,
                ),
                child: const Icon(
                  Icons.check,
                  size: 80,
                  color: LuxuryTheme.pureBlack,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Payment Verified Text
            const Text(
              'Payment Verified',
              style: TextStyle(
                color: LuxuryTheme.pureBlack,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // Transaction ID
            if (payment?.transactionId != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: LuxuryTheme.darkGray,
                  borderRadius: BorderRadius.circular(LuxuryTheme.radiusS),
                ),
                child: Text(
                  'Transaction ID: ${payment!.transactionId}',
                  style: const TextStyle(
                    color: LuxuryTheme.lightGray,
                    fontSize: 12,
                  ),
                ),
              ),

            const SizedBox(height: 32),

            // Loading indicator
            const SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                color: LuxuryTheme.vibrantGold,
                strokeWidth: 3,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Generating your bill...',
              style: TextStyle(color: LuxuryTheme.mediumGray, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

