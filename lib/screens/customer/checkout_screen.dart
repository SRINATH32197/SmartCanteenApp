import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/luxury_components.dart';
import 'payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPaymentMethod = 'Paytm/UPI';
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final items = cartProvider.items;
    final subtotal = cartProvider.totalAmount;
    final tax = subtotal * 0.05;
    final deliveryFee = 0.0; // No delivery fee for canteen
    final total = subtotal + tax + deliveryFee;

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: LuxuryTheme.pureWhite,
        foregroundColor: LuxuryTheme.pureBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: LuxuryTheme.ngpBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Summary Section
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: LuxuryTheme.softBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.receipt_long,
                          color: LuxuryTheme.ngpBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Order summary',
                        style: TextStyle(
                          color: LuxuryTheme.pureBlack,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Order Items
                  DarkCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        ...items.asMap().entries.map((entry) {
                          final item = entry.value;
                          final isLast = entry.key == items.length - 1;
                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.menuItem.name} x${item.quantity}',
                                      style: const TextStyle(
                                        color: LuxuryTheme.mediumGray,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '₹${(item.menuItem.price * item.quantity).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: LuxuryTheme.pureBlack,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              if (!isLast) const SizedBox(height: 12),
                            ],
                          );
                        }),
                        const SizedBox(height: 16),
                        const Divider(
                          color: LuxuryTheme.lightBorder,
                          height: 1,
                        ),
                        const SizedBox(height: 16),

                        // Subtotal
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Item(s) total',
                              style: TextStyle(
                                color: LuxuryTheme.mediumGray,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '₹${subtotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: LuxuryTheme.pureBlack,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Taxes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Taxes and charges',
                              style: TextStyle(
                                color: LuxuryTheme.mediumGray,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '₹${tax.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: LuxuryTheme.pureBlack,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Delivery Fee
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Delivery Fee',
                              style: TextStyle(
                                color: LuxuryTheme.mediumGray,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              deliveryFee == 0
                                  ? 'FREE'
                                  : '₹${deliveryFee.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: deliveryFee == 0
                                    ? LuxuryTheme.success
                                    : LuxuryTheme.white,
                                fontSize: 14,
                                fontWeight: deliveryFee == 0
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Total Section
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: LuxuryTheme.softBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet,
                          color: LuxuryTheme.ngpBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Total',
                        style: TextStyle(
                          color: LuxuryTheme.pureBlack,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '₹${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: LuxuryTheme.ngpBlue,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Payment Method Section
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: LuxuryTheme.softBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.payment,
                          color: LuxuryTheme.ngpBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Payment Method',
                        style: TextStyle(
                          color: LuxuryTheme.pureBlack,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Payment Options
                  _buildPaymentOption(
                    'Paytm/UPI',
                    Icons.qr_code_scanner,
                    'Paytm/UPI',
                  ),
                  const SizedBox(height: 12),
                  _buildPaymentOption(
                    'Paytm',
                    Icons.account_balance_wallet,
                    'Paytm',
                  ),
                ],
              ),
            ),
          ),

          // Bottom Button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: LuxuryTheme.pureWhite,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isProcessing
                      ? null
                      : () => _proceedToPay(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LuxuryTheme.ngpBlue,
                    foregroundColor: LuxuryTheme.pureWhite,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(LuxuryTheme.radiusS),
                    ),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: LuxuryTheme.pureWhite,
                            strokeWidth: 2,
                          ),
                        )
                      : const FittedBox(
                          child: Text(
                            'PROCEED TO PAY',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(String title, IconData icon, String value) {
    final isSelected = _selectedPaymentMethod == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      child: DarkCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? LuxuryTheme.softBlue
                    : LuxuryTheme.backgroundGray,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? LuxuryTheme.ngpBlue
                      : LuxuryTheme.lightBorder,
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? LuxuryTheme.ngpBlue
                    : LuxuryTheme.mediumGray,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected
                      ? LuxuryTheme.pureBlack
                      : LuxuryTheme.mediumGray,
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: LuxuryTheme.ngpBlue,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _proceedToPay(BuildContext context) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);

      // Step 5: Create Order
      final order = await orderProvider.createOrder(
        userId: authProvider.userId ?? 'guest',
        userName: authProvider.userName ?? 'Guest',
        cartItems: cartProvider.items,
      );

      setState(() {
        _isProcessing = false;
      });

      // Navigate to payment screen
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PaymentScreen(order: order)),
        );
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating order: $e'),
            backgroundColor: LuxuryTheme.error,
          ),
        );
      }
    }
  }
}
