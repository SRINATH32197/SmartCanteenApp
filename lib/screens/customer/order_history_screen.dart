import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../widgets/luxury_components.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final orderProvider = Provider.of<OrderProvider>(context);
    final orders = orderProvider.orderHistory;

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.05),
              child: Text(
                'Order History',
                style: TextStyle(
                  color: LuxuryTheme.ngpBlue,
                  fontSize: screenWidth * 0.07,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Orders List
            Expanded(
              child: orders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 80,
                            color: LuxuryTheme.mediumGray.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No orders yet',
                            style: TextStyle(
                              color: LuxuryTheme.lightGray,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Your order history will appear here',
                            style: TextStyle(
                              color: LuxuryTheme.mediumGray,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        return _buildOrderCard(
                          context,
                          orders[index],
                          screenWidth,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    Order order,
    double screenWidth,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: DarkCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.orderId}',
                      style: TextStyle(
                        color: LuxuryTheme.pureBlack,
                        fontSize: screenWidth * 0.04,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(order.createdAt),
                      style: TextStyle(
                        color: LuxuryTheme.mediumGray,
                        fontSize: screenWidth * 0.03,
                      ),
                    ),
                  ],
                ),
                _buildStatusChip(order.status),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(color: LuxuryTheme.darkBorder, height: 1),
            const SizedBox(height: 12),

            // Order Items
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: item.isVeg ? Colors.green : Colors.red,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: item.isVeg ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${item.name} x${item.quantity}',
                        style: const TextStyle(
                          color: LuxuryTheme.lightGray,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Text(
                      '₹${(item.price * item.quantity).toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: LuxuryTheme.pureBlack,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            const Divider(color: LuxuryTheme.darkBorder, height: 1),
            const SizedBox(height: 12),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '₹${order.total.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: LuxuryTheme.vibrantGold,
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            // Reorder Button
            if (order.status == OrderStatus.completed ||
                order.status == OrderStatus.redeemed)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Items added to cart'),
                          backgroundColor: LuxuryTheme.vibrantGold,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LuxuryTheme.charcoal,
                      foregroundColor: LuxuryTheme.vibrantGold,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Reorder'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(OrderStatus status) {
    Color color;
    String label;

    switch (status) {
      case OrderStatus.pendingPayment:
        color = LuxuryTheme.warning;
        label = 'Pending Payment';
        break;
      case OrderStatus.paid:
        color = LuxuryTheme.info;
        label = 'Paid';
        break;
      case OrderStatus.preparing:
        color = LuxuryTheme.info;
        label = 'Preparing';
        break;
      case OrderStatus.ready:
        color = LuxuryTheme.success;
        label = 'Ready';
        break;
      case OrderStatus.redeemed:
        color = LuxuryTheme.success;
        label = 'Picked Up';
        break;
      case OrderStatus.completed:
        color = LuxuryTheme.success;
        label = 'Completed';
        break;
      case OrderStatus.cancelled:
        color = LuxuryTheme.error;
        label = 'Cancelled';
        break;
      case OrderStatus.paymentFailed:
        color = LuxuryTheme.error;
        label = 'Payment Failed';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(LuxuryTheme.radiusRound),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today, ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday, ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
