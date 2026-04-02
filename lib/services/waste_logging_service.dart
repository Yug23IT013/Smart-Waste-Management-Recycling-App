import 'dart:async';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';
import '../models/waste_category.dart';
import '../models/response_models.dart';
import 'local_storage_service.dart';
import 'connectivity_service.dart';
import 'api_service.dart';

/// Main service for managing waste logging
class WasteLoggingService {
  final LocalStorageService _storageService;
  final ConnectivityService _connectivityService;
  final ApiService _apiService;
  final Logger logger = Logger();

  WasteLoggingService({
    required LocalStorageService storageService,
    required ConnectivityService connectivityService,
    required ApiService apiService,
  })  : _storageService = storageService,
        _connectivityService = connectivityService,
        _apiService = apiService;
  /// Log a new waste entry
  Future<String> logWaste({
    required WasteCategory category,
    required double quantity,
    required String unit,
    required String userId,
    String? description,
    String? location,
    String? imageUrl,
  }) async {
    try {
      final id = const Uuid().v4();
      final now = DateTime.now();

      final wasteLog = <String, dynamic>{
        'id': id,
        'category': category.name,
        'quantity': quantity,
        'unit': unit,
        'description': description,
        'timestamp': now.toIso8601String(),
        'userId': userId,
        'location': location,
        'isSynced': false,
        'syncedAt': null,
        'imageUrl': imageUrl,
      };

      await _storageService.saveWasteLog(wasteLog);
      await _storageService.addToSyncQueue(id);

      logger.i('Waste logged successfully: $id');

      // Try to sync if connected (fire and forget)
      _connectivityService.isConnected().then((isConnected) {
        if (isConnected) {
          _syncWasteLogs().then((_) {
            logger.i('Background sync completed');
          }).catchError((e) {
            logger.e('Background sync error: $e');
          });
        }
      });

      return id;
    } catch (e) {
      logger.e('Error logging waste: $e');
      rethrow;
    }
  }
  /// Update an existing waste log
  Future<void> updateWasteLog({
    required String id,
    required WasteCategory category,
    required double quantity,
    required String unit,
    String? description,
    String? location,
  }) async {
    try {
      final existingLog = _storageService.getWasteLog(id);
      if (existingLog == null) {
        throw Exception('Waste log not found');
      }

      final updatedLog = <String, dynamic>{
        'id': id,
        'category': category.name,
        'quantity': quantity,
        'unit': unit,
        'description': description,
        'timestamp': existingLog['timestamp'],
        'userId': existingLog['userId'],
        'location': location,
        'isSynced': false,
        'syncedAt': null,
        'imageUrl': existingLog['imageUrl'],
      };

      await _storageService.saveWasteLog(updatedLog);
      await _storageService.addToSyncQueue(id);

      logger.i('Waste log updated: $id');
    } catch (e) {
      logger.e('Error updating waste log: $e');
      rethrow;
    }
  }
  /// Get all waste logs
  List<Map<String, dynamic>> getAllWasteLogs() {
    try {
      return _storageService.getAllWasteLogs();
    } catch (e) {
      logger.e('Error getting all waste logs: $e');
      return [];
    }
  }

  /// Get waste logs for a specific user
  List<Map<String, dynamic>> getUserWasteLogs(String userId) {
    try {
      return getAllWasteLogs()
          .where((log) => (log['userId'] as String?) == userId)
          .toList();
    } catch (e) {
      logger.e('Error getting user waste logs: $e');
      return [];
    }
  }

  /// Get waste logs by category
  List<Map<String, dynamic>> getWasteLogsByCategory(WasteCategory category) {
    try {
      return getAllWasteLogs()
          .where((log) => (log['category'] as String?) == category.name)
          .toList();
    } catch (e) {
      logger.e('Error getting waste logs by category: $e');
      return [];
    }
  }
  /// Get waste statistics
  WasteStatistics getWasteStatistics({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) {
    try {
      final start = startDate ?? DateTime.now().subtract(const Duration(days: 30));
      final end = endDate ?? DateTime.now();

      List<Map<String, dynamic>> logs = _storageService.getWasteLogsByDateRange(start, end);

      if (userId != null) {
        logs = logs.where((log) => (log['userId'] as String?) == userId).toList();
      }

      double totalQuantity = 0;
      final quantityByCategory = <String, double>{};

      for (final log in logs) {
        final qty = log['quantity'] as double? ?? 0;
        totalQuantity += qty;
        final cat = log['category'] as String? ?? 'unknown';
        quantityByCategory[cat] = (quantityByCategory[cat] ?? 0) + qty;
      }

      return WasteStatistics(
        totalQuantity: totalQuantity,
        quantityByCategory: quantityByCategory,
        dateRange: start,
        totalEntries: logs.length,
      );
    } catch (e) {
      logger.e('Error getting waste statistics: $e');
      return WasteStatistics(
        totalQuantity: 0,
        quantityByCategory: {},
        dateRange: DateTime.now(),
        totalEntries: 0,
      );
    }
  }
  /// Sync waste logs with server
  Future<SyncStatistics> _syncWasteLogs() async {
    try {
      final unsyncedLogs = _storageService.getUnsyncedWasteLogs();

      if (unsyncedLogs.isEmpty) {
        logger.i('No logs to sync');
        return _getSyncStatistics();
      }

      final logsToSync = unsyncedLogs.toList();

      final result = await _apiService.uploadWasteLogs(logsToSync, null);

      if (result['success'] == true) {
        // Mark logs as synced
        for (final log in unsyncedLogs) {
          final logId = log['id'] as String?;
          if (logId != null) {
            await _storageService.updateSyncStatus(logId, true, DateTime.now());
            await _storageService.removeFromSyncQueue(logId);
          }
        }
        logger.i('${unsyncedLogs.length} logs synced successfully');
      } else {
        logger.e('Sync failed: ${result['error']}');
      }

      return _getSyncStatistics();
    } catch (e) {
      logger.e('Error syncing waste logs: $e');
      return _getSyncStatistics();
    }
  }
  /// Get sync statistics
  SyncStatistics _getSyncStatistics() {
    try {
      final stats = _storageService.getStatistics();
      return SyncStatistics(
        totalLogs: stats['totalLogs'] as int? ?? 0,
        syncedLogs: stats['syncedLogs'] as int? ?? 0,
        pendingLogs: stats['unsyncedLogs'] as int? ?? 0,
        lastSyncTime: null,
      );
    } catch (e) {
      logger.e('Error getting sync statistics: $e');
      return SyncStatistics(
        totalLogs: 0,
        syncedLogs: 0,
        pendingLogs: 0,
      );
    }
  }

  /// Delete a waste log
  Future<void> deleteWasteLog(String id) async {
    try {
      await _storageService.deleteWasteLog(id);
      await _storageService.removeFromSyncQueue(id);
      logger.i('Waste log deleted: $id');
    } catch (e) {
      logger.e('Error deleting waste log: $e');
      rethrow;
    }
  }
  /// Get disposal guidance for a category
  Future<Map<String, dynamic>> getDisposalGuidance(WasteCategory category) async {
    try {
      return await _apiService.getWasteGuidance(category.name);
    } catch (e) {
      logger.e('Error getting disposal guidance: $e');
      return {'success': false, 'error': 'Failed to fetch guidance'};
    }
  }
}
