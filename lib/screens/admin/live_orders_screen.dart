import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import 'order_detail_screen.dart';

class LiveOrdersScreen extends StatefulWidget {
  const LiveOrdersScreen({super.key});

  @override
  State<LiveOrdersScreen> createState() => _LiveOrdersScreenState();
}

class _LiveOrdersScreenState extends State<LiveOrdersScreen> {
  OrderStatus? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final allOrders = orderProvider.orderHistory;

    // Filter orders
    final filteredOrders = _selectedFilter == null
        ? allOrders
        : allOrders.where((order) => order.status == _selectedFilter).toList();

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Live Orders'),
        backgroundColor: LuxuryTheme.backgroundGray,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Status Filter
          _buildStatusFilter(),

          // Orders List
          Expanded(
            child: filteredOrders.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      return _buildOrderCard(context, filteredOrders[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip('All', null),
          const SizedBox(width: 8),
          _buildFilterChip('Paid', OrderStatus.paid),
          const SizedBox(width: 8),
          _buildFilterChip('Preparing', OrderStatus.preparing),
          const SizedBox(width: 8),
          _buildFilterChip('Ready', OrderStatus.ready),
          const SizedBox(width: 8),
          _buildFilterChip('Redeemed', OrderStatus.redeemed),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, OrderStatus? status) {
    final isSelected = _selectedFilter == status;
    final color = _getStatusColor(status);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = status;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.2)
              : LuxuryTheme.darkGray,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : LuxuryTheme.darkBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? color : LuxuryTheme.lightGray,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    final statusColor = _getStatusColor(order.status);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LuxuryTheme.darkGray,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: statusColor.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderId,
                        style: const TextStyle(
                          color: LuxuryTheme.pureBlack,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: LuxuryTheme.lightGray,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(order.status, statusColor),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.restaurant,
                      color: LuxuryTheme.vibrantGold,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${order.items.length} items',
                      style: const TextStyle(
                        color: LuxuryTheme.lightGray,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Text(
                  '₹${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: LuxuryTheme.vibrantGold,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatTime(order.createdAt),
              style: const TextStyle(
                color: LuxuryTheme.mediumGray,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(OrderStatus status, Color color) {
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 80,
            color: LuxuryTheme.mediumGray.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No orders found',
            style: TextStyle(color: LuxuryTheme.lightGray, fontSize: 18),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(OrderStatus? status) {
    if (status == null) return LuxuryTheme.vibrantGold;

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

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${dateTime.day}/${dateTime.month} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }
}

