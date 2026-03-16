import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import 'order_detail_screen.dart';

class KitchenQueueScreen extends StatelessWidget {
  const KitchenQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final allOrders = orderProvider.orderHistory;

    // Separate orders by status
    final newOrders = allOrders
        .where((order) => order.status == OrderStatus.paid)
        .toList();
    final preparingOrders = allOrders
        .where((order) => order.status == OrderStatus.preparing)
        .toList();
    final readyOrders = allOrders
        .where((order) => order.status == OrderStatus.ready)
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth <= 600;

        if (isMobile) {
          return DefaultTabController(
            length: 3,
            child: Scaffold(
              backgroundColor: LuxuryTheme.backgroundGray,
              appBar: AppBar(
                title: const Text('Kitchen Queue'),
                backgroundColor: LuxuryTheme.backgroundGray,
                elevation: 0,
                bottom: TabBar(
                  indicatorColor: LuxuryTheme.ngpBlue,
                  labelColor: LuxuryTheme.ngpBlue,
                  unselectedLabelColor: LuxuryTheme.mediumGray,
                  tabs: [
                    Tab(text: 'New (${newOrders.length})'),
                    Tab(text: 'Preparing (${preparingOrders.length})'),
                    Tab(text: 'Ready (${readyOrders.length})'),
                  ],
                ),
              ),
              body: TabBarView(
                children: [
                  _buildColumn(
                    context,
                    'New Orders',
                    newOrders,
                    LuxuryTheme.info,
                  ),
                  _buildColumn(
                    context,
                    'Preparing',
                    preparingOrders,
                    LuxuryTheme.warning,
                  ),
                  _buildColumn(
                    context,
                    'Ready',
                    readyOrders,
                    LuxuryTheme.success,
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: LuxuryTheme.backgroundGray,
          appBar: AppBar(
            title: const Text('Kitchen Queue'),
            backgroundColor: LuxuryTheme.backgroundGray,
            elevation: 0,
          ),
          body: Row(
            children: [
              Expanded(
                child: _buildColumn(
                  context,
                  'New Orders',
                  newOrders,
                  LuxuryTheme.info,
                ),
              ),
              Expanded(
                child: _buildColumn(
                  context,
                  'Preparing',
                  preparingOrders,
                  LuxuryTheme.warning,
                ),
              ),
              Expanded(
                child: _buildColumn(
                  context,
                  'Ready',
                  readyOrders,
                  LuxuryTheme.success,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildColumn(
    BuildContext context,
    String title,
    List<Order> orders,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: LuxuryTheme.darkGray.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${orders.length}',
                    style: const TextStyle(
                      color: LuxuryTheme.pureBlack,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? Center(
                    child: Text(
                      'No orders',
                      style: TextStyle(
                        color: LuxuryTheme.mediumGray.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      return _buildOrderCard(context, orders[index], color);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: LuxuryTheme.darkGray,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order.orderId,
              style: const TextStyle(
                color: LuxuryTheme.pureBlack,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              order.userName,
              style: const TextStyle(
                color: LuxuryTheme.lightGray,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.items.length} items',
                  style: const TextStyle(
                    color: LuxuryTheme.mediumGray,
                    fontSize: 10,
                  ),
                ),
                Text(
                  '₹${order.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: LuxuryTheme.vibrantGold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
