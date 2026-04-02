import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

/// Local database service for storing waste logs offline
/// Uses JSON-serializable Maps for simplicity
class LocalStorageService {
  static const String _wasteLogs = 'waste_logs';
  static const String _syncQueue = 'sync_queue';

  late Box<Map<dynamic, dynamic>> _wasteLogsBox;
  late Box<Map<dynamic, dynamic>> _syncQueueBox;
  final Logger logger = Logger();

  /// Initialize Hive and open boxes
  Future<void> initialize() async {
    try {
      await Hive.initFlutter();

      // Open boxes with Map type
      _wasteLogsBox = await Hive.openBox<Map>(_wasteLogs);
      _syncQueueBox = await Hive.openBox<Map>(_syncQueue);

      logger.i('LocalStorageService initialized successfully');
    } catch (e) {
      logger.e('Error initializing LocalStorageService: $e');
      rethrow;
    }
  }

  /// Save a waste log to local storage
  Future<void> saveWasteLog(Map<String, dynamic> wasteLog) async {
    try {
      await _wasteLogsBox.put(wasteLog['id'], wasteLog);
      logger.i('Waste log saved: ${wasteLog['id']}');
    } catch (e) {
      logger.e('Error saving waste log: $e');
      rethrow;
    }
  }

  /// Get a waste log by ID
  Map<String, dynamic>? getWasteLog(String id) {
    try {
      final log = _wasteLogsBox.get(id);
      if (log != null) {
        return Map<String, dynamic>.from(log);
      }
      return null;
    } catch (e) {
      logger.e('Error getting waste log: $e');
      return null;
    }
  }

  /// Get all waste logs
  List<Map<String, dynamic>> getAllWasteLogs() {
    try {
      return _wasteLogsBox.values
          .map((log) => Map<String, dynamic>.from(log))
          .toList();
    } catch (e) {
      logger.e('Error getting all waste logs: $e');
      return [];
    }
  }

  /// Get all unsynced waste logs
  List<Map<String, dynamic>> getUnsyncedWasteLogs() {
    try {
      return _wasteLogsBox.values
          .where((log) => (log['isSynced'] as bool?) == false)
          .map((log) => Map<String, dynamic>.from(log))
          .toList();
    } catch (e) {
      logger.e('Error getting unsynced waste logs: $e');
      return [];
    }
  }

  /// Get waste logs within a date range
  List<Map<String, dynamic>> getWasteLogsByDateRange(DateTime start, DateTime end) {
    try {
      return _wasteLogsBox.values
          .where((log) {
            final timestamp = DateTime.parse(log['timestamp'].toString());
            return timestamp.isAfter(start) && timestamp.isBefore(end);
          })
          .map((log) => Map<String, dynamic>.from(log))
          .toList();
    } catch (e) {
      logger.e('Error getting waste logs by date range: $e');
      return [];
    }
  }

  /// Delete a waste log
  Future<void> deleteWasteLog(String id) async {
    try {
      await _wasteLogsBox.delete(id);
      logger.i('Waste log deleted: $id');
    } catch (e) {
      logger.e('Error deleting waste log: $e');
      rethrow;
    }
  }

  /// Update a waste log's sync status
  Future<void> updateSyncStatus(String id, bool synced, DateTime? syncedAt) async {
    try {
      final log = _wasteLogsBox.get(id);
      if (log != null) {
        final updatedLog = Map<String, dynamic>.from(log);
        updatedLog['isSynced'] = synced;
        updatedLog['syncedAt'] = syncedAt?.toIso8601String() ?? DateTime.now().toIso8601String();
        await _wasteLogsBox.put(id, updatedLog);
        logger.i('Waste log sync status updated: $id');
      }
    } catch (e) {
      logger.e('Error updating sync status: $e');
      rethrow;
    }
  }

  /// Clear all waste logs
  Future<void> clearAllWasteLogs() async {
    try {
      await _wasteLogsBox.clear();
      logger.i('All waste logs cleared');
    } catch (e) {
      logger.e('Error clearing waste logs: $e');
      rethrow;
    }
  }

  /// Add to sync queue
  Future<void> addToSyncQueue(String logId) async {
    try {
      await _syncQueueBox.put(logId, {'timestamp': DateTime.now().toIso8601String()});
      logger.i('Added to sync queue: $logId');
    } catch (e) {
      logger.e('Error adding to sync queue: $e');
      rethrow;
    }
  }

  /// Get sync queue
  List<String> getSyncQueue() {
    try {
      return _syncQueueBox.keys.cast<String>().toList();
    } catch (e) {
      logger.e('Error getting sync queue: $e');
      return [];
    }
  }

  /// Remove from sync queue
  Future<void> removeFromSyncQueue(String logId) async {
    try {
      await _syncQueueBox.delete(logId);
      logger.i('Removed from sync queue: $logId');
    } catch (e) {
      logger.e('Error removing from sync queue: $e');
      rethrow;
    }
  }

  /// Get statistics
  Map<String, dynamic> getStatistics() {
    try {
      final allLogs = _wasteLogsBox.values.toList();
      final syncedCount = allLogs.where((log) => (log['isSynced'] as bool?) == true).length;
      final unsyncedCount = allLogs.length - syncedCount;      Map<dynamic, dynamic>? lastLog;
      if (allLogs.isNotEmpty) {
        lastLog = allLogs.reduce((a, b) {
          final timeA = DateTime.parse(a['timestamp'].toString());
          final timeB = DateTime.parse(b['timestamp'].toString());
          return timeA.isAfter(timeB) ? a : b;
        });
      }

      return {
        'totalLogs': allLogs.length,
        'syncedLogs': syncedCount,
        'unsyncedLogs': unsyncedCount,
        'lastLog': lastLog != null ? Map<String, dynamic>.from(lastLog) : null,
      };
    } catch (e) {
      logger.e('Error getting statistics: $e');
      return {
        'totalLogs': 0,
        'syncedLogs': 0,
        'unsyncedLogs': 0,
      };
    }
  }

  /// Close the storage service
  Future<void> close() async {
    try {
      await _wasteLogsBox.close();
      await _syncQueueBox.close();
      logger.i('LocalStorageService closed');
    } catch (e) {
      logger.e('Error closing LocalStorageService: $e');
    }
  }
}
