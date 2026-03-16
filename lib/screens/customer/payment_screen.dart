import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../config/theme_config.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import 'payment_verification_screen.dart';

class PaymentScreen extends StatefulWidget {
  final Order order;

  const PaymentScreen({super.key, required this.order});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? _qrData;

  @override
  void initState() {
    super.initState();
    _generateQR();
  }

  void _generateQR() {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final qrData = orderProvider.generatePaymentQR(widget.order);
    setState(() {
      _qrData = qrData;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('QR Payment'),
        backgroundColor: LuxuryTheme.pureWhite,
        foregroundColor: LuxuryTheme.pureBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: LuxuryTheme.ngpBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // QR Code with Golden Frame
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      LuxuryTheme.ngpBlue.withValues(alpha: 0.1),
                      LuxuryTheme.ngpBlue.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: LuxuryTheme.ngpBlue, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: LuxuryTheme.ngpBlue.withValues(alpha: 0.1),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // QR Code
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(
                          0xFFFFF8DC,
                        ), // Cream/beige background
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: _qrData != null
                          ? QrImageView(
                              data: _qrData!,
                              version: QrVersions.auto,
                              size: 280,
                              backgroundColor: const Color(0xFFFFF8DC),
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: Colors.black,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: Colors.black,
                              ),
                            )
                          : const SizedBox(
                              width: 280,
                              height: 280,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: LuxuryTheme.vibrantGold,
                                ),
                              ),
                            ),
                    ),

                    // Golden Corner Decorations
                    Positioned(
                      top: 0,
                      left: 0,
                      child: _buildCornerDecoration(),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Transform.rotate(
                        angle: 1.5708, // 90 degrees
                        child: _buildCornerDecoration(),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Transform.rotate(
                        angle: -1.5708, // -90 degrees
                        child: _buildCornerDecoration(),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Transform.rotate(
                        angle: 3.14159, // 180 degrees
                        child: _buildCornerDecoration(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Scan to Pay Text
              const Text(
                'Scan to Pay',
                style: TextStyle(
                  color: LuxuryTheme.pureBlack,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),

              const SizedBox(height: 20),

              // Amount Display
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [LuxuryTheme.softBlue, LuxuryTheme.pureWhite],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: LuxuryTheme.ngpBlue, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.currency_rupee,
                      color: LuxuryTheme.ngpBlue,
                      size: 32,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.order.total.toStringAsFixed(2),
                      style: const TextStyle(
                        color: LuxuryTheme.ngpBlue,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Order ID
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: LuxuryTheme.pureWhite,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: LuxuryTheme.lightBorder),
                ),
                child: Text(
                  'Order ID: ${widget.order.orderId}',
                  style: const TextStyle(
                    color: LuxuryTheme.mediumGray,
                    fontSize: 14,
                    fontFamily: 'monospace',
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Simulate Payment Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _simulatePayment(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LuxuryTheme.ngpBlue,
                    foregroundColor: LuxuryTheme.pureWhite,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 8,
                    shadowColor: LuxuryTheme.ngpBlue.withValues(alpha: 0.5),
                  ),
                  child: const Text(
                    'Simulate Payment (Demo)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Instructions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LuxuryTheme.pureWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: LuxuryTheme.lightBorder),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.qr_code_scanner,
                      color: LuxuryTheme.ngpBlue.withValues(alpha: 0.7),
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Scan the QR code using any UPI app',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LuxuryTheme.mediumGray,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'to complete the payment',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LuxuryTheme.mediumGray,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCornerDecoration() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: LuxuryTheme.ngpBlue, width: 4),
          left: BorderSide(color: LuxuryTheme.ngpBlue, width: 4),
        ),
      ),
    );
  }

  Future<void> _simulatePayment(BuildContext context) async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: LuxuryTheme.ngpBlue),
      ),
    );

    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);

      // Step 7 & 8: Process and verify payment
      await orderProvider.processPayment(
        orderId: widget.order.orderId,
        amount: widget.order.total,
        method: PaymentMethod.upi,
        upiId: 'user@paytm',
      );

      if (context.mounted) {
        Navigator.pop(context); // Close loading

        // Navigate to verification screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PaymentVerificationScreen()),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: $e'),
            backgroundColor: LuxuryTheme.error,
          ),
        );
      }
    }
  }
}

