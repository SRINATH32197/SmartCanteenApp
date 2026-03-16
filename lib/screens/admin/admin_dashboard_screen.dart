import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import 'inventory_status_screen.dart';
import 'analytics_screen.dart';
import 'staff_logs_screen.dart';
import 'admin_notifications_screen.dart';
import 'admin_menu_screen.dart';
import 'qr_scanner_screen.dart';
import '../../services/admin_logger.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    final authProvider = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final userName = authProvider.userName ?? 'Admin';
    final pendingOrders = orderProvider
        .getAllBills()
        .where((bill) => !bill.isRedeemed)
        .length;

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student-Style Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'System Overview,',
                          style: TextStyle(
                            color: LuxuryTheme.mediumGray,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          userName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: LuxuryTheme.ngpBlue,
                            fontSize: screenWidth * 0.065,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildNotificationBadge(context),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quick Stats Section (Refined)
                    _buildQuickStats(context, orderProvider, pendingOrders),

                    const SizedBox(height: 32),

                    const Text(
                      'Management Console',
                      style: TextStyle(
                        color: LuxuryTheme.pureBlack,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Feature Grid (Student Dashboard Style)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth > 600
                            ? 3
                            : 2;
                        return GridView.count(
                          crossAxisCount: crossAxisCount,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: constraints.maxWidth > 600
                              ? 1.0
                              : 0.9,
                          children: [
                            _buildCategoryStyleCard(
                              context,
                              'Scan QR',
                              Icons.qr_code_scanner,
                              LuxuryTheme.ngpBlue,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const QRScannerScreen(),
                                ),
                              ),
                            ),
                            _buildCategoryStyleCard(
                              context,
                              'Manage Menu',
                              Icons.restaurant_menu,
                              LuxuryTheme.ngpBlue,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AdminMenuScreen(),
                                ),
                              ),
                            ),
                            _buildCategoryStyleCard(
                              context,
                              'Inventory',
                              Icons.inventory_2_outlined,
                              LuxuryTheme.success,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const InventoryStatusScreen(),
                                ),
                              ),
                            ),
                            _buildCategoryStyleCard(
                              context,
                              'Analytics',
                              Icons.analytics_outlined,
                              const Color(0xFF9C27B0),
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AnalyticsScreen(),
                                ),
                              ),
                            ),
                            _buildCategoryStyleCard(
                              context,
                              'Staff Logs',
                              Icons.assignment_ind_outlined,
                              const Color(0xFF00BCD4),
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const StaffLogsScreen(),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: screenHeight * 0.04),

                    const Text(
                      'Live Activity Feed',
                      style: TextStyle(
                        color: LuxuryTheme.pureBlack,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildLiveActivityFeed(context),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationBadge(BuildContext context) {
    return IconButton(
      icon: const Icon(
        Icons.notifications_outlined,
        color: LuxuryTheme.ngpBlue,
        size: 28,
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminNotificationsScreen()),
        );
      },
    );
  }

  Widget _buildCategoryStyleCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: LuxuryTheme.pureWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: LuxuryTheme.lightBorder, width: 1),
          boxShadow: LuxuryTheme.softShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
                color: color.withValues(alpha: 0.1),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: LuxuryTheme.pureBlack,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(
    BuildContext context,
    OrderProvider orderProvider,
    int pendingOrders,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LuxuryTheme.softBlue,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: LuxuryTheme.ngpBlue.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          Expanded(
            child: _buildStatItem(
              icon: Icons.pending_actions,
              label: 'Pending',
              value: pendingOrders.toString(),
              color: LuxuryTheme.warning,
              screenWidth: MediaQuery.of(context).size.width,
            ),
          ),
          Container(width: 1, height: 30, color: LuxuryTheme.lightBorder),
          Expanded(
            child: _buildStatItem(
              icon: Icons.check_circle,
              label: 'Today',
              value: orderProvider.todayOrderCount.toString(),
              color: LuxuryTheme.success,
              screenWidth: MediaQuery.of(context).size.width,
            ),
          ),
          Container(width: 1, height: 30, color: LuxuryTheme.lightBorder),
          Expanded(
            child: _buildStatItem(
              icon: Icons.trending_up,
              label: 'Revenue',
              value: '₹${orderProvider.todayRevenue.toStringAsFixed(0)}',
              color: LuxuryTheme.ngpBlue,
              screenWidth: MediaQuery.of(context).size.width,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required double screenWidth,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: screenWidth * 0.07),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: LuxuryTheme.mediumGray,
            fontSize: screenWidth * 0.03,
          ),
        ),
      ],
    );
  }

  Widget _buildLiveActivityFeed(BuildContext context) {
    return Consumer<AdminLogger>(
      builder: (context, logger, _) {
        final actions = logger.getRecentActions(limit: 5);
        if (actions.isEmpty) {
          return Center(
            child: Text(
              'No recent activity',
              style: TextStyle(
                color: LuxuryTheme.mediumGray.withValues(alpha: 0.5),
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LuxuryTheme.pureWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LuxuryTheme.lightBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: LuxuryTheme.softBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.history,
                      color: LuxuryTheme.ngpBlue,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          action.toString(),
                          style: const TextStyle(
                            color: LuxuryTheme.pureBlack,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          _formatActionTime(action.timestamp),
                          style: const TextStyle(
                            color: LuxuryTheme.mediumGray,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatActionTime(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
