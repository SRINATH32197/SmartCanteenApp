import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/order_provider.dart';
import 'bill_preview_screen.dart';

class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({super.key});

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen> {
  @override
  void initState() {
    super.initState();
    _generateBill();
  }

  Future<void> _generateBill() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final order = orderProvider.currentOrder;

    if (order != null) {
      // Step 9: Generate Bill
      await orderProvider.generateBill(order);

      // Auto navigate to bill preview
      if (mounted) {
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const BillPreviewScreen()),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    final orderProvider = Provider.of<OrderProvider>(context);
    final order = orderProvider.currentOrder;

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: 32,
            vertical: screenHeight * 0.05,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success Icon
              Container(
                width: screenWidth * 0.25,
                height: screenWidth * 0.25,
                decoration: BoxDecoration(
                  color: LuxuryTheme.success,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: LuxuryTheme.success.withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.check,
                  size: screenWidth * 0.15,
                  color: LuxuryTheme.pureWhite,
                ),
              ),

              const SizedBox(height: 32),

              // Success Text
              Text(
                'Payment Successful',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: LuxuryTheme.pureBlack,
                  fontSize: screenWidth * 0.07,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),

              const SizedBox(height: 24),

              // Order Details Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: LuxuryTheme.pureWhite,
                  borderRadius: BorderRadius.circular(LuxuryTheme.radiusM),
                  border: Border.all(color: LuxuryTheme.darkBorder, width: 1),
                ),
                child: Column(
                  children: [
                    _buildDetailRow('Order Number', order?.orderId ?? 'N/A'),
                    const SizedBox(height: 12),
                    const Divider(color: LuxuryTheme.darkBorder, height: 1),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Bill ID',
                      order?.billId ?? 'Generating...',
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: LuxuryTheme.darkBorder, height: 1),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Order Created',
                      _formatTime(order?.createdAt),
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: LuxuryTheme.darkBorder, height: 1),
                    const SizedBox(height: 12),
                    _buildDetailRow('Staff ID', 'indiancanva'),
                  ],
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
                'Preparing your bill...',
                style: TextStyle(color: LuxuryTheme.mediumGray, fontSize: 14),
              ),

              const SizedBox(height: 8),

              TextButton(
                onPressed: () {
                  // View Details action
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Details',
                      style: TextStyle(
                        color: LuxuryTheme.vibrantGold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      color: LuxuryTheme.vibrantGold,
                      size: 16,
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

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: LuxuryTheme.lightGray, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: LuxuryTheme.pureBlack,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year;
    return '$hour:$minute, $day/$month/$year';
  }
}
