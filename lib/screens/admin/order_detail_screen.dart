import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_logger.dart';
import '../../models/admin_action.dart';

class OrderDetailScreen extends StatelessWidget {
  final Order order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: LuxuryTheme.backgroundGray,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    LuxuryTheme.vibrantGold.withValues(alpha: 0.2),
                    LuxuryTheme.vibrantGold.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: LuxuryTheme.vibrantGold, width: 2),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Order ID',
                            style: TextStyle(
                              color: LuxuryTheme.lightGray,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            order.orderId,
                            style: const TextStyle(
                              color: LuxuryTheme.pureBlack,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      _buildStatusBadge(order.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Customer',
                              style: TextStyle(
                                color: LuxuryTheme.mediumGray,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              order.userName,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: LuxuryTheme.pureBlack,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              color: LuxuryTheme.mediumGray,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '₹${order.total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: LuxuryTheme.ngpBlue,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Items List
            const Text(
              'Order Items',
              style: TextStyle(
                color: LuxuryTheme.pureBlack,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...order.items.map((item) => _buildItemCard(item)),

            const SizedBox(height: 24),

            // Status Control (if not completed/redeemed)
            if (order.status != OrderStatus.completed &&
                order.status != OrderStatus.redeemed &&
                order.status != OrderStatus.cancelled)
              _buildStatusControl(context, orderProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(OrderItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LuxuryTheme.pureWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LuxuryTheme.lightBorder),
      ),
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${item.quantity} × ₹${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: LuxuryTheme.lightGray,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹${item.totalPrice.toStringAsFixed(2)}',
            style: const TextStyle(
              color: LuxuryTheme.vibrantGold,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusControl(
    BuildContext context,
    OrderProvider orderProvider,
  ) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final adminLogger = Provider.of<AdminLogger>(context, listen: false);
    final currentUser = authProvider.currentUser;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuxuryTheme.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LuxuryTheme.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Update Status',
            style: TextStyle(
              color: LuxuryTheme.pureBlack,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (order.status == OrderStatus.paid)
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      orderProvider.startPreparation(order.orderId);
                      if (currentUser != null && currentUser.isAdmin) {
                        adminLogger.logAction(
                          admin: currentUser,
                          actionType: AdminActionType.changedOrderStatus,
                          targetId: order.orderId,
                          details: {'newStatus': 'preparing'},
                        );
                      }
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LuxuryTheme.warning,
                      foregroundColor: LuxuryTheme.pureBlack,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Start Preparing'),
                  ),
                ),
              if (order.status == OrderStatus.preparing) ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      orderProvider.markOrderReady(order.orderId);
                      if (currentUser != null && currentUser.isAdmin) {
                        adminLogger.logAction(
                          admin: currentUser,
                          actionType: AdminActionType.changedOrderStatus,
                          targetId: order.orderId,
                          details: {'newStatus': 'ready'},
                        );
                      }
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LuxuryTheme.success,
                      foregroundColor: LuxuryTheme.pureBlack,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Mark as Ready'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pendingPayment:
        return LuxuryTheme.warning;
      case OrderStatus.paid:
        return LuxuryTheme.info;
      case OrderStatus.preparing:
        return LuxuryTheme.warning;
      case OrderStatus.ready:
        return LuxuryTheme.success;
      case OrderStatus.redeemed:
        return const Color(0xFF9C27B0);
      case OrderStatus.completed:
        return LuxuryTheme.success;
      case OrderStatus.cancelled:
        return LuxuryTheme.error;
      case OrderStatus.paymentFailed:
        return LuxuryTheme.error;
    }
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pendingPayment:
        return 'PENDING';
      case OrderStatus.paid:
        return 'PAID';
      case OrderStatus.preparing:
        return 'PREPARING';
      case OrderStatus.ready:
        return 'READY';
      case OrderStatus.redeemed:
        return 'REDEEMED';
      case OrderStatus.completed:
        return 'COMPLETED';
      case OrderStatus.cancelled:
        return 'CANCELLED';
      case OrderStatus.paymentFailed:
        return 'FAILED';
    }
  }
}
