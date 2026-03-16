import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/order_provider.dart';
import '../../providers/cart_provider.dart';
import 'order_status_screen.dart';
import 'bill_details_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BillPreviewScreen extends StatelessWidget {
  const BillPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final bill = orderProvider.currentBill;
    final order = orderProvider.currentOrder;

    if (bill == null) {
      return const Scaffold(
        backgroundColor: LuxuryTheme.backgroundGray,
        body: Center(
          child: CircularProgressIndicator(color: LuxuryTheme.vibrantGold),
        ),
      );
    }

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Printer Icon
            // QR Code Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: LuxuryTheme.pureWhite,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: LuxuryTheme.vibrantGold.withValues(alpha: 0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
                border: Border.all(color: LuxuryTheme.vibrantGold, width: 2),
              ),
              child: QrImageView(
                data: bill.qrCode,
                version: QrVersions.auto,
                size: 200.0,
                backgroundColor: LuxuryTheme.pureWhite,
                foregroundColor: LuxuryTheme.pureBlack,
              ),
            ),

            const SizedBox(height: 32),

            // Instructions
            const Text(
              'Scan to Pick Up',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: LuxuryTheme.pureBlack,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Show this QR code to the canteen staff\nto verify and collect your order.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: LuxuryTheme.mediumGray,
                fontSize: 14,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 16),

            // Bill ID
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: LuxuryTheme.darkGray.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Bill ID: ${bill.billId}',
                style: const TextStyle(
                  color: LuxuryTheme.mediumGray,
                  fontSize: 12,
                  fontFamily: 'Courier', // Monospace for ID
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 48),

            // Continue Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Clear cart and navigate to order status
                    final cartProvider = Provider.of<CartProvider>(
                      context,
                      listen: false,
                    );
                    cartProvider.clear();

                    // Step 11: Start preparation (auto-triggered)
                    orderProvider.startPreparation(order!.orderId);

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OrderStatusScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LuxuryTheme.vibrantGold,
                    foregroundColor: LuxuryTheme.pureBlack,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(LuxuryTheme.radiusS),
                    ),
                  ),
                  child: const Text(
                    'View Order Status',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Bill Preview (Optional)
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BillDetailsScreen(bill: bill),
                  ),
                );
              },
              child: const Text(
                'View Full Bill Details',
                style: TextStyle(
                  color: LuxuryTheme.vibrantGold,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
