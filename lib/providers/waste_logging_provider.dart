import 'package:flutter/material.dart';
import '../models/waste_category.dart';
import '../services/waste_logging_service.dart';

/// Provider for waste logging service state management
class WasteLoggingProvider with ChangeNotifier {
  final WasteLoggingService _wasteLoggingService;

  WasteLoggingProvider(this._wasteLoggingService);

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Log a new waste entry
  Future<bool> logWaste({
    required WasteCategory category,
    required double quantity,
    required String unit,
    required String userId,
    String? description,
    String? location,
    String? imageUrl,
  }) async {
    try {      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      await _wasteLoggingService.logWaste(
        category: category,
        quantity: quantity,
        unit: unit,
        userId: userId,
        description: description,
        location: location,
        imageUrl: imageUrl,
      );

      _isLoading = false;
      _successMessage = 'Waste logged successfully!';
      notifyListeners();

      // Clear success message after 3 seconds
      await Future.delayed(const Duration(seconds: 3));
      _successMessage = null;
      notifyListeners();

      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error: $e';
      notifyListeners();
      return false;
    }
  }

  /// Get all waste logs
  List<dynamic> getAllWasteLogs() {
    try {
      return _wasteLoggingService.getAllWasteLogs();
    } catch (e) {
      _errorMessage = 'Error fetching logs: $e';
      notifyListeners();
      return [];
    }
  }

  /// Get waste statistics
  dynamic getWasteStatistics({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) {
    try {
      return _wasteLoggingService.getWasteStatistics(
        startDate: startDate,
        endDate: endDate,
        userId: userId,
      );
    } catch (e) {
      _errorMessage = 'Error fetching statistics: $e';
      notifyListeners();
      return null;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear success message
  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }
}
