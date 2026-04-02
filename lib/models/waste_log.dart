import 'waste_category.dart';

/// Model representing a waste log entry
class WasteLog {
  /// Unique identifier for the waste log
  final String id;

  /// Category of waste
  final WasteCategory category;

  /// Weight/quantity of waste in kg
  final double quantity;

  /// Unit of measurement (kg, liters, etc.)
  final String unit;

  /// Description of the waste
  final String? description;

  /// Timestamp when waste was logged
  final DateTime timestamp;

  /// User ID who logged the waste
  final String userId;

  /// Location coordinates (latitude, longitude)
  final String? location;

  /// Sync status - true if synced with server, false if pending
  final bool isSynced;

  /// Server sync timestamp
  final DateTime? syncedAt;

  /// Photo or image reference
  final String? imageUrl;

  /// Additional metadata
  final Map<String, dynamic>? metadata;

  WasteLog({
    required this.id,
    required this.category,
    required this.quantity,
    required this.unit,
    this.description,
    required this.timestamp,
    required this.userId,
    this.location,
    this.isSynced = false,
    this.syncedAt,
    this.imageUrl,
    this.metadata,
  });

  /// Create a new WasteLog with updated fields
  WasteLog copyWith({
    String? id,
    WasteCategory? category,
    double? quantity,
    String? unit,
    String? description,
    DateTime? timestamp,
    String? userId,
    String? location,
    bool? isSynced,
    DateTime? syncedAt,
    String? imageUrl,
    Map<String, dynamic>? metadata,
  }) {
    return WasteLog(
      id: id ?? this.id,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      userId: userId ?? this.userId,
      location: location ?? this.location,
      isSynced: isSynced ?? this.isSynced,
      syncedAt: syncedAt ?? this.syncedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      metadata: metadata ?? this.metadata,
    );  }

  @override
  String toString() {
    return 'WasteLog(id: $id, category: ${category.displayName}, quantity: $quantity$unit, synced: $isSynced)';
  }
}
