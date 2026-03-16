import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/order_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    // Calculate best selling items from history
    final itemCounts = <String, int>{};
    for (var order in orderProvider.orderHistory) {
      for (var item in order.items) {
        final itemName = item.name;
        final quantity = item.quantity;
        itemCounts[itemName] = (itemCounts[itemName] ?? 0) + quantity.toInt();
      }
    }

    final sortedItems = itemCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Analytics & Reports'),
        backgroundColor: LuxuryTheme.pureWhite,
        foregroundColor: LuxuryTheme.pureBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: LuxuryTheme.ngpBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today's Stats
            _buildStatsGrid(context, orderProvider),

            const SizedBox(height: 24),

            // Best Selling Items
            const Text(
              'Best Selling Items',
              style: TextStyle(
                color: LuxuryTheme.pureBlack,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (sortedItems.isEmpty)
              const Text(
                'No data available',
                style: TextStyle(color: LuxuryTheme.lightGray),
              )
            else
              ...sortedItems.take(5).map((entry) {
                return _buildBestSellingItem(
                  entry.key,
                  entry.value,
                  LuxuryTheme.ngpBlue,
                );
              }),

            const SizedBox(height: 24),
            // ... truncated for brevety, targetContent will match carefully

            // Peak Hours
            const Text(
              'Peak Hours',
              style: TextStyle(
                color: LuxuryTheme.pureBlack,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildPeakHourCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, OrderProvider orderProvider) {
    final screenWidth = MediaQuery.of(context).size.width;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: screenWidth > 360 ? 1.5 : 1.2,
      children: [
        _buildStatCard(
          context,
          'Orders Today',
          orderProvider.todayOrderCount.toString(),
          Icons.receipt,
          LuxuryTheme.info,
        ),
        _buildStatCard(
          context,
          'Revenue',
          '₹${orderProvider.todayRevenue.toStringAsFixed(0)}',
          Icons.currency_rupee,
          LuxuryTheme.success,
        ),
        _buildStatCard(
          context,
          'Avg Prep Time',
          '0 min', // TODO: Implement real avg prep time
          Icons.timer,
          LuxuryTheme.warning,
        ),
        _buildStatCard(
          context,
          'Completed',
          orderProvider.todayCompletedCount.toString(),
          Icons.check_circle,
          LuxuryTheme.ngpBlue,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: LuxuryTheme.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LuxuryTheme.lightBorder),
        boxShadow: LuxuryTheme.softShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: screenWidth * 0.06),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: screenWidth * 0.05,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: LuxuryTheme.mediumGray,
              fontSize: screenWidth * 0.03,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBestSellingItem(String name, int count, Color color) {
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
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                color: LuxuryTheme.pureBlack,
                fontSize: 14,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count orders',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeakHourCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuxuryTheme.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LuxuryTheme.lightBorder),
        boxShadow: LuxuryTheme.softShadow,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  '12:00 PM - 2:00 PM',
                  style: TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'Lunch Rush',
                style: TextStyle(color: LuxuryTheme.ngpBlue, fontSize: 12),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  '7:00 PM - 9:00 PM',
                  style: TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'Dinner Rush',
                style: TextStyle(color: LuxuryTheme.ngpBlue, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
