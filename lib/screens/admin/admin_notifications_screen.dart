import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock notifications
    final notifications = [
      {'type': 'alert', 'message': 'Order spike detected', 'time': 'Just now'},
      {
        'type': 'warning',
        'message': 'Low stock: Dal Makhani',
        'time': '5 min ago',
      },
      {
        'type': 'info',
        'message': 'Peak hour starting soon',
        'time': '15 min ago',
      },
    ];

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: LuxuryTheme.backgroundGray,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          return _buildNotificationCard(notifications[index]);
        },
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final color = _getNotificationColor(notification['type']);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuxuryTheme.darkGray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            _getNotificationIcon(notification['type']),
            color: color,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification['message'],
                  style: const TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  notification['time'],
                  style: const TextStyle(
                    color: LuxuryTheme.mediumGray,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'alert':
        return LuxuryTheme.error;
      case 'warning':
        return LuxuryTheme.warning;
      case 'info':
        return LuxuryTheme.info;
      default:
        return LuxuryTheme.mediumGray;
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'alert':
        return Icons.error_outline;
      case 'warning':
        return Icons.warning_amber;
      case 'info':
        return Icons.info_outline;
      default:
        return Icons.notifications;
    }
  }
}

