import 'package:flutter/foundation.dart';
import '../models/inventory_item.dart';
import '../database/database_helper.dart';

class InventoryProvider with ChangeNotifier {
  List<InventoryItem> _items = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<InventoryItem> get items => _searchQuery.isEmpty
      ? _items
      : _items.where((item) =>
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.category.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

  bool get isLoading => _isLoading;
  int get itemCount => _items.length;
  
  double get totalInventoryValue {
    return _items.fold(0, (sum, item) => sum + item.totalValue);
  }

  List<InventoryItem> get lowStockItems {
    return _items.where((item) => item.isLowStock).toList();
  }

  Map<String, int> get categoryCount {
    final Map<String, int> counts = {};
    for (var item in _items) {
      counts[item.category] = (counts[item.category] ?? 0) + 1;
    }
    return counts;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      _items = await DatabaseHelper.instance.readAll();
    } catch (e) {
      debugPrint('Error loading items: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addItem(InventoryItem item) async {
    try {
      await DatabaseHelper.instance.create(item);
      await loadItems();
    } catch (e) {
      debugPrint('Error adding item: $e');
      rethrow;
    }
  }

  Future<void> updateItem(InventoryItem item) async {
    try {
      await DatabaseHelper.instance.update(item);
      await loadItems();
    } catch (e) {
      debugPrint('Error updating item: $e');
      rethrow;
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      await DatabaseHelper.instance.delete(id);
      await loadItems();
    } catch (e) {
      debugPrint('Error deleting item: $e');
      rethrow;
    }
  }

  Future<void> updateQuantity(String id, int newQuantity) async {
    final item = _items.firstWhere((item) => item.id == id);
    final updatedItem = item.copyWith(quantity: newQuantity);
    await updateItem(updatedItem);
  }
}