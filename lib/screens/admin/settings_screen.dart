import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _peakHourMode = false;
  bool _autoRefresh = true;
  bool _soundAlerts = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: LuxuryTheme.backgroundGray,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'General Settings',
            style: TextStyle(
              color: LuxuryTheme.vibrantGold,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildSettingCard(
            'Peak Hour Mode',
            'Disable slow items during rush',
            _peakHourMode,
            (value) => setState(() => _peakHourMode = value),
          ),
          _buildSettingCard(
            'Auto Refresh',
            'Refresh orders every 5 seconds',
            _autoRefresh,
            (value) => setState(() => _autoRefresh = value),
          ),
          _buildSettingCard(
            'Sound Alerts',
            'Play sound for new orders',
            _soundAlerts,
            (value) => setState(() => _soundAlerts = value),
          ),

          const SizedBox(height: 24),

          const Text(
            'App Information',
            style: TextStyle(
              color: LuxuryTheme.vibrantGold,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoCard('Version', '1.0.0'),
          _buildInfoCard('Canteen ID', 'CANTEEN_001'),
          _buildInfoCard('Admin ID', 'ADMIN_001'),
        ],
      ),
    );
  }

  Widget _buildSettingCard(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuxuryTheme.darkGray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LuxuryTheme.darkBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: LuxuryTheme.lightGray,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuxuryTheme.darkGray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LuxuryTheme.darkBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: LuxuryTheme.lightGray, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              color: LuxuryTheme.pureBlack,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

