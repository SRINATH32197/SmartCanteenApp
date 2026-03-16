import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import '../customer/main_navigation_screen.dart';

class OrderStatusScreen extends StatefulWidget {
  const OrderStatusScreen({super.key});

  @override
  State<OrderStatusScreen> createState() => _OrderStatusScreenState();
}

class _OrderStatusScreenState extends State<OrderStatusScreen> {
  @override
  void initState() {
    super.initState();
    // Schedule order progress simulation after the build completes
    // This prevents provider notifications during the build phase
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _simulateOrderProgress();
    });
  }

  Future<void> _simulateOrderProgress() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final order = orderProvider.currentOrder;

    if (order == null) return;

    // Wait 3 seconds then mark as ready
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      // Step 12: Mark order as READY
      await orderProvider.markOrderReady(order.orderId);

      // Wait another 2 seconds then complete the order
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        // Step 15: Complete order (saves to history)
        await orderProvider.completeOrder(order.orderId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final order = orderProvider.currentOrder;

    if (order == null) {
      return const Scaffold(
        backgroundColor: LuxuryTheme.backgroundGray,
        body: Center(
          child: Text(
            'No active order',
            style: TextStyle(color: LuxuryTheme.mediumGray),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: LuxuryTheme.ngpBlue,
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MainNavigationScreen(),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                  const Expanded(
                    child: Text(
                      'Order Status',
                      style: TextStyle(
                        color: LuxuryTheme.pureBlack,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Status Icon
                      _buildStatusIcon(order.status),

                      const SizedBox(height: 32),

                      // Status Text
                      Text(
                        _getStatusText(order.status),
                        style: const TextStyle(
                          color: LuxuryTheme.pureBlack,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Order ID
                      Text(
                        'Order #${order.orderId}',
                        style: const TextStyle(
                          color: LuxuryTheme.mediumGray,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 48),

                      // Status Timeline
                      _buildStatusTimeline(order.status),

                      const SizedBox(height: 48),

                      // Action Button
                      if (order.status == OrderStatus.ready)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              _showPickupInstructions(context);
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
                            child: const Text(
                              'Ready for Pickup',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(OrderStatus status) {
    IconData icon;
    Color color;

    switch (status) {
      case OrderStatus.preparing:
        icon = Icons.restaurant;
        color = LuxuryTheme.info;
        break;
      case OrderStatus.ready:
        icon = Icons.check_circle;
        color = LuxuryTheme.success;
        break;
      case OrderStatus.completed:
        icon = Icons.check_circle;
        color = LuxuryTheme.success;
        break;
      default:
        icon = Icons.hourglass_empty;
        color = LuxuryTheme.warning;
    }

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 3),
      ),
      child: Icon(icon, size: 70, color: color),
    );
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.preparing:
        return 'Food Prepared';
      case OrderStatus.ready:
        return 'Order Ready!';
      case OrderStatus.redeemed:
        return 'Order Picked Up';
      case OrderStatus.completed:
        return 'Order Completed!';
      default:
        return 'Processing...';
    }
  }

  Widget _buildStatusTimeline(OrderStatus currentStatus) {
    return Column(
      children: [
        _buildTimelineItem(
          'Order Placed',
          true,
          currentStatus.index >= OrderStatus.paid.index,
        ),
        _buildTimelineItem(
          'Preparing',
          currentStatus.index >= OrderStatus.preparing.index,
          currentStatus.index > OrderStatus.preparing.index,
        ),
        _buildTimelineItem(
          'Ready for Pickup',
          currentStatus.index >= OrderStatus.ready.index,
          currentStatus.index > OrderStatus.ready.index,
        ),
      ],
    );
  }

  Widget _buildTimelineItem(String label, bool isActive, bool isCompleted) {
    return Row(
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isCompleted
                    ? LuxuryTheme.success
                    : isActive
                    ? LuxuryTheme.ngpBlue
                    : LuxuryTheme.lightBorder,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive
                      ? LuxuryTheme.ngpBlue
                      : LuxuryTheme.lightBorder,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: LuxuryTheme.pureWhite,
                    )
                  : null,
            ),
            if (label != 'Ready for Pickup')
              Container(
                width: 2,
                height: 40,
                color: isActive ? LuxuryTheme.ngpBlue : LuxuryTheme.lightBorder,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Text(
          label,
          style: TextStyle(
            color: isActive ? LuxuryTheme.pureBlack : LuxuryTheme.mediumGray,
            fontSize: 16,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  void _showPickupInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LuxuryTheme.pureWhite,
        title: const Text(
          'Pickup Instructions',
          style: TextStyle(color: LuxuryTheme.pureBlack),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '1. Show your physical bill to the counter staff',
              style: TextStyle(color: LuxuryTheme.mediumGray),
            ),
            SizedBox(height: 8),
            Text(
              '2. Staff will scan the QR code on your bill',
              style: TextStyle(color: LuxuryTheme.mediumGray),
            ),
            SizedBox(height: 8),
            Text(
              '3. Collect your order',
              style: TextStyle(color: LuxuryTheme.mediumGray),
            ),
            SizedBox(height: 16),
            Text(
              'Note: QR code can only be scanned once',
              style: TextStyle(
                color: LuxuryTheme.warning,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Got it',
              style: TextStyle(color: LuxuryTheme.ngpBlue),
            ),
          ),
        ],
      ),
    );
  }
}

