import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../services/admin_logger.dart';
import '../../models/admin_action.dart';

class StaffLogsScreen extends StatelessWidget {
  const StaffLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final adminLogger = Provider.of<AdminLogger>(context);
    final activities = adminLogger.getRecentActions();

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Staff Activity Logs'),
        backgroundColor: LuxuryTheme.backgroundGray,
        elevation: 0,
      ),
      body: activities.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final activity = activities[index];
                return _buildActivityCard(activity);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: LuxuryTheme.mediumGray.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No activity logs yet',
            style: TextStyle(color: LuxuryTheme.lightGray),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(AdminAction activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuxuryTheme.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LuxuryTheme.lightBorder),
        boxShadow: LuxuryTheme.softShadow,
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
              Icons.person,
              color: LuxuryTheme.ngpBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.adminName,
                  style: const TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${activity.actionType.displayName}${activity.targetId != null ? " - ${activity.targetId}" : ""}',
                  style: const TextStyle(
                    color: LuxuryTheme.mediumGray,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(activity.timestamp),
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
      return '${dateTime.day}/${dateTime.month} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, "0")}';
    }
  }
}
