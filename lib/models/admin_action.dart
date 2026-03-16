/// Admin action types for audit logging
enum AdminActionType {
  viewedAllOrders,
  changedOrderStatus,
  cancelledOrder,
  redeemedBill,
  disabledUser,
  enabledUser,
  changedUserRole,
  toggledPeakHourMode,
  disabledMenuItem,
  enabledMenuItem,
  viewedAnalytics,
  viewedStaffLogs,
  systemOverride;

  String get displayName {
    switch (this) {
      case AdminActionType.viewedAllOrders:
        return 'Viewed All Orders';
      case AdminActionType.changedOrderStatus:
        return 'Changed Order Status';
      case AdminActionType.cancelledOrder:
        return 'Cancelled Order';
      case AdminActionType.redeemedBill:
        return 'Redeemed Bill';
      case AdminActionType.disabledUser:
        return 'Disabled User';
      case AdminActionType.enabledUser:
        return 'Enabled User';
      case AdminActionType.changedUserRole:
        return 'Changed User Role';
      case AdminActionType.toggledPeakHourMode:
        return 'Toggled Peak Hour Mode';
      case AdminActionType.disabledMenuItem:
        return 'Disabled Menu Item';
      case AdminActionType.enabledMenuItem:
        return 'Enabled Menu Item';
      case AdminActionType.viewedAnalytics:
        return 'Viewed Analytics';
      case AdminActionType.viewedStaffLogs:
        return 'Viewed Staff Logs';
      case AdminActionType.systemOverride:
        return 'System Override';
    }
  }
}

/// Admin action log entry
class AdminAction {
  final String actionId;
  final String adminId;
  final String adminName;
  final AdminActionType actionType;
  final String? targetId; // orderId, userId, itemId, etc.
  final Map<String, dynamic>? details;
  final DateTime timestamp;

  AdminAction({
    required this.actionId,
    required this.adminId,
    required this.adminName,
    required this.actionType,
    this.targetId,
    this.details,
    required this.timestamp,
  });

  factory AdminAction.fromJson(Map<String, dynamic> json) {
    return AdminAction(
      actionId: json['actionId'] as String,
      adminId: json['adminId'] as String,
      adminName: json['adminName'] as String,
      actionType: AdminActionType.values.firstWhere(
        (e) => e.name == json['actionType'],
      ),
      targetId: json['targetId'] as String?,
      details: json['details'] as Map<String, dynamic>?,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'actionId': actionId,
      'adminId': adminId,
      'adminName': adminName,
      'actionType': actionType.name,
      'targetId': targetId,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  String toString() {
    return '${actionType.displayName} by $adminName at ${timestamp.toLocal()}';
  }
}
