class InventoryItem {
  final String? id;
  final String name;
  final String category;
  final int quantity;
  final double price;
  final String? description;
  final DateTime dateAdded;
  final DateTime? lastUpdated;
  final int minStockLevel;

  InventoryItem({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.price,
    this.description,
    DateTime? dateAdded,
    this.lastUpdated,
    this.minStockLevel = 10,
  }) : dateAdded = dateAdded ?? DateTime.now();

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'quantity': quantity,
      'price': price,
      'description': description,
      'dateAdded': dateAdded.toIso8601String(),
      'lastUpdated': lastUpdated?.toIso8601String(),
      'minStockLevel': minStockLevel,
    };
  }

  // Create from Map
  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      quantity: map['quantity'],
      price: map['price'],
      description: map['description'],
      dateAdded: DateTime.parse(map['dateAdded']),
      lastUpdated: map['lastUpdated'] != null 
          ? DateTime.parse(map['lastUpdated']) 
          : null,
      minStockLevel: map['minStockLevel'] ?? 10,
    );
  }

  // Copy with method for updates
  InventoryItem copyWith({
    String? id,
    String? name,
    String? category,
    int? quantity,
    double? price,
    String? description,
    DateTime? dateAdded,
    DateTime? lastUpdated,
    int? minStockLevel,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      description: description ?? this.description,
      dateAdded: dateAdded ?? this.dateAdded,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      minStockLevel: minStockLevel ?? this.minStockLevel,
    );
  }

  bool get isLowStock => quantity <= minStockLevel;
  double get totalValue => quantity * price;
}