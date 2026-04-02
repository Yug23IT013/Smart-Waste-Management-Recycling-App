import 'package:logger/logger.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service to manage network connectivity
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final Logger logger = Logger();

  /// Check if device is connected to internet
  Future<bool> isConnected() async {
    try {
      final result = await _connectivity.checkConnectivity();
      // In newer versions, result is a List<ConnectivityResult>
      bool isOnline = false;
      if (result is List) {
        isOnline = (result as List).isNotEmpty;
      } else {
        // In older versions, result is ConnectivityResult
        isOnline = result != ConnectivityResult.none;
      }
      return isOnline;
    } catch (e) {
      logger.e('Error checking connectivity: $e');
      return false;
    }
  }  /// Get connection type
  Future<ConnectivityResult?> getConnectionType() async {
    try {
      final result = await _connectivity.checkConnectivity();
      if (result is List) {
        final list = result as List<ConnectivityResult>;
        return list.isNotEmpty ? list[0] : null;
      }
      return result != ConnectivityResult.none ? result : null;
    } catch (e) {
      logger.e('Error getting connection type: $e');
      return null;
    }
  }

  /// Stream connectivity changes
  Stream<bool> onConnectivityChanged() {
    return _connectivity.onConnectivityChanged.map((result) {
      if (result is List) {
        return (result as List).isNotEmpty;
      }
      return result != ConnectivityResult.none;
    });
  }
}
