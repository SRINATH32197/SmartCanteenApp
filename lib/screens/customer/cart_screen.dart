import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/luxury_components.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cartProvider = Provider.of<CartProvider>(context);
    final items = cartProvider.items;

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: Text(
          'My Cart',
          style: TextStyle(
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: LuxuryTheme.pureWhite,
        foregroundColor: LuxuryTheme.pureBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: LuxuryTheme.ngpBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 100,
                    color: LuxuryTheme.mediumGray.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your cart is empty',
                    style: TextStyle(
                      color: LuxuryTheme.mediumGray,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add items to get started',
                    style: TextStyle(
                      color: LuxuryTheme.mediumGray,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Cart Items
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.all(screenWidth * 0.05),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return _buildCartItem(
                        context,
                        items[index],
                        cartProvider,
                        screenWidth,
                      );
                    },
                  ),
                ),

                // Bottom Summary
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
                    child: Column(
                      children: [
                        // Subtotal
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Subtotal',
                              style: TextStyle(
                                color: LuxuryTheme.mediumGray,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '₹${cartProvider.totalAmount.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: LuxuryTheme.pureBlack,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Taxes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Taxes & Fees',
                              style: TextStyle(
                                color: LuxuryTheme.mediumGray,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '₹${(cartProvider.totalAmount * 0.05).toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: LuxuryTheme.pureBlack,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(
                          color: LuxuryTheme.lightBorder,
                          height: 1,
                        ),
                        const SizedBox(height: 12),

                        // Total
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total',
                              style: TextStyle(
                                color: LuxuryTheme.pureBlack,
                                fontSize: screenWidth * 0.045,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '₹${(cartProvider.totalAmount * 1.05).toStringAsFixed(0)}',
                              style: TextStyle(
                                color: LuxuryTheme.ngpBlue,
                                fontSize: screenWidth * 0.05,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Checkout Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CheckoutScreen(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: LuxuryTheme.ngpBlue,
                              foregroundColor: LuxuryTheme.pureWhite,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  LuxuryTheme.radiusS,
                                ),
                              ),
                            ),
                            child: Text(
                              'Proceed to Checkout',
                              style: TextStyle(
                                fontSize: screenWidth * 0.045,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildCartItem(
    BuildContext context,
    CartItem item,
    CartProvider cartProvider,
    double screenWidth,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: DarkCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Image
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: LuxuryTheme.backgroundGray,
                borderRadius: BorderRadius.circular(LuxuryTheme.radiusS),
              ),
              child: Icon(
                Icons.restaurant,
                size: 35,
                color: LuxuryTheme.ngpBlue.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(width: 12),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.menuItem.name,
                    style: TextStyle(
                      color: LuxuryTheme.pureBlack,
                      fontSize: screenWidth * 0.04,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: item.menuItem.isVeg
                                ? Colors.green
                                : Colors.red,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Icon(
                          Icons.circle,
                          size: 6,
                          color: item.menuItem.isVeg
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '₹${item.menuItem.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: LuxuryTheme.ngpBlue,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Quantity Controls
                  Row(
                    children: [
                      // Decrease Button
                      GestureDetector(
                        onTap: () {
                          if (item.quantity > 1) {
                            cartProvider.updateQuantity(
                              item.menuItem.itemId,
                              item.quantity - 1,
                            );
                          } else {
                            cartProvider.removeItem(item.menuItem.itemId);
                          }
                        },
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: LuxuryTheme.backgroundGray,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: LuxuryTheme.lightBorder,
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.remove,
                            color: LuxuryTheme.ngpBlue,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Quantity
                      Text(
                        '${item.quantity}',
                        style: const TextStyle(
                          color: LuxuryTheme.pureBlack,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Increase Button
                      GestureDetector(
                        onTap: () {
                          cartProvider.updateQuantity(
                            item.menuItem.itemId,
                            item.quantity + 1,
                          );
                        },
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: LuxuryTheme.ngpBlue,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: LuxuryTheme.pureWhite,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Delete Button
            IconButton(
              onPressed: () {
                cartProvider.removeItem(item.menuItem.itemId);
              },
              icon: const Icon(Icons.delete_outline, color: LuxuryTheme.error),
            ),
          ],
        ),
      ),
    );
  }
}
