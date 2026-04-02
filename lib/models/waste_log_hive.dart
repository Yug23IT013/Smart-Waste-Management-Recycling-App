/// Hive model for storing waste logs locally
class WasteLogHive {
  final String id;
  final String category;
  final double quantity;
  final String unit;
  final String? description;
  final String timestamp;
  final String userId;
  final String? location;
  final bool isSynced;
  final String? syncedAt;
  final String? imageUrl;

  WasteLogHive({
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
  });

  /// Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'description': description,
      'timestamp': timestamp,
      'userId': userId,
      'location': location,
      'isSynced': isSynced,
      'syncedAt': syncedAt,
      'imageUrl': imageUrl,
    };
  }

  /// Create from Map
  factory WasteLogHive.fromMap(Map<String, dynamic> map) {
    return WasteLogHive(
      id: map['id'] as String,
      category: map['category'] as String,
      quantity: map['quantity'] as double,
      unit: map['unit'] as String,
      description: map['description'] as String?,
      timestamp: map['timestamp'] as String,
      userId: map['userId'] as String,
      location: map['location'] as String?,
      isSynced: map['isSynced'] as bool? ?? false,
      syncedAt: map['syncedAt'] as String?,
      imageUrl: map['imageUrl'] as String?,
    );
  }
}
