import 'package:flutter/material.dart';
import '../models/admin_action.dart';
import '../models/user_model.dart';

/// Service for logging admin actions
class AdminLogger with ChangeNotifier {
  static final AdminLogger _instance = AdminLogger._internal();
  factory AdminLogger() => _instance;
  AdminLogger._internal();

  final List<AdminAction> _actionLog = [];

  /// Log an admin action
  void logAction({
    required User admin,
    required AdminActionType actionType,
    String? targetId,
    Map<String, dynamic>? details,
  }) {
    if (!admin.isAdmin) {
      throw Exception('Only admins can perform logged actions');
    }

    final action = AdminAction(
      actionId: 'ACT${DateTime.now().millisecondsSinceEpoch}',
      adminId: admin.userId,
      adminName: admin.name,
      actionType: actionType,
      targetId: targetId,
      details: details,
      timestamp: DateTime.now(),
    );

    _actionLog.add(action);
    notifyListeners();

    // In production, this would also send to backend
    _sendToBackend(action);
  }

  /// Get all logged actions
  List<AdminAction> getAllActions() {
    return List.unmodifiable(_actionLog);
  }

  /// Get actions by admin
  List<AdminAction> getActionsByAdmin(String adminId) {
    return _actionLog.where((action) => action.adminId == adminId).toList();
  }

  /// Get actions by type
  List<AdminAction> getActionsByType(AdminActionType type) {
    return _actionLog.where((action) => action.actionType == type).toList();
  }

  /// Get recent actions
  List<AdminAction> getRecentActions({int limit = 50}) {
    final sorted = List<AdminAction>.from(_actionLog)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted.take(limit).toList();
  }

  /// Clear all logs (admin only, for testing)
  void clearLogs() {
    _actionLog.clear();
    notifyListeners();
  }

  /// Send action to backend (mock implementation)
  Future<void> _sendToBackend(AdminAction action) async {
    // In production, this would send to backend API
    // await apiService.logAdminAction(action.toJson());

    // For now, just log internally (no console output in production)
    // Debug: print('ADMIN ACTION LOGGED: ${action.toString()}');
  }
}
