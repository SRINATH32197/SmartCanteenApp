import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import 'admin_dashboard_screen.dart';
import 'admin_menu_screen.dart';
import 'live_orders_screen.dart';
import 'kitchen_queue_screen.dart';
import 'profile_screen.dart';

class AdminNavigationScreen extends StatefulWidget {
  const AdminNavigationScreen({super.key});

  @override
  State<AdminNavigationScreen> createState() => _AdminNavigationScreenState();
}

class _AdminNavigationScreenState extends State<AdminNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const AdminDashboardScreen(),
    const AdminMenuScreen(),
    const LiveOrdersScreen(),
    const KitchenQueueScreen(),
    const AdminProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: LuxuryTheme.darkGray,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
          border: Border(
            top: BorderSide(
              color: LuxuryTheme.vibrantGold.withValues(alpha: 0.2),
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: _buildNavItem(
                    Icons.dashboard_outlined,
                    Icons.dashboard,
                    'Home',
                    0,
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    Icons.restaurant_menu_outlined,
                    Icons.restaurant_menu,
                    'Menu',
                    1,
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    Icons.receipt_long_outlined,
                    Icons.receipt_long,
                    'Orders',
                    2,
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    Icons.kitchen_outlined,
                    Icons.kitchen,
                    'Kitchen',
                    3,
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    Icons.admin_panel_settings_outlined,
                    Icons.admin_panel_settings,
                    'Profile',
                    4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData outlineIcon,
    IconData filledIcon,
    String label,
    int index,
  ) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? LuxuryTheme.vibrantGold : LuxuryTheme.lightGray;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? LuxuryTheme.vibrantGold.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? filledIcon : outlineIcon, color: color, size: 22),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: LuxuryTheme.vibrantGold,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
