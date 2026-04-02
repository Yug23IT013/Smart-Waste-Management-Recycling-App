/// Response model for API operations
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? error;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.error,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'],
      error: json['error'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'error': error,
    };
  }
}

/// Sync statistics
class SyncStatistics {
  final int totalLogs;
  final int syncedLogs;
  final int pendingLogs;
  final DateTime? lastSyncTime;
  final String? lastSyncError;

  SyncStatistics({
    required this.totalLogs,
    required this.syncedLogs,
    required this.pendingLogs,
    this.lastSyncTime,
    this.lastSyncError,
  });

  int get syncProgress => totalLogs > 0 ? (syncedLogs * 100) ~/ totalLogs : 0;
}

/// Waste statistics for dashboard
class WasteStatistics {
  final double totalQuantity;
  final Map<String, double> quantityByCategory;
  final DateTime dateRange;
  final int totalEntries;

  WasteStatistics({
    required this.totalQuantity,
    required this.quantityByCategory,
    required this.dateRange,
    required this.totalEntries,
  });
}
