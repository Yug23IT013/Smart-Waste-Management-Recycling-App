/// Enumeration of waste categories
enum WasteCategory {
  organic('Organic', 'Food waste, leaves, garden waste', 0xFF66BB6A),
  plastic('Plastic', 'Bottles, bags, containers', 0xFF42A5F5),
  eWaste('E-Waste', 'Electronics, batteries, gadgets', 0xFF29B6F6),
  paper('Paper', 'Newspaper, cardboard, books', 0xFFFFCA28),
  metal('Metal', 'Aluminum, tin, scrap metal', 0xFF78909C),
  glass('Glass', 'Bottles, jars, containers', 0xFFB0BEC5),
  hazardous('Hazardous', 'Chemicals, paints, oils', 0xFFEF5350);

  final String displayName;
  final String description;
  final int color;

  const WasteCategory(this.displayName, this.description, this.color);

  /// Get category from string value
  static WasteCategory? fromString(String? value) {
    try {
      return WasteCategory.values.firstWhere(
        (e) => e.name == value,
      );
    } catch (e) {
      return null;
    }
  }
}
