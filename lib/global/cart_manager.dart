import 'package:flutter/material.dart';

class CartManager extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];
  final Set<int> _selectedIndexes = {};

  List<Map<String, dynamic>> get items => List.unmodifiable(_items);
  Set<int> get selectedIndexes => _selectedIndexes;

  int get count => _items.length;

  void add(Map<String, dynamic> item) {
    _items.add(item);
    notifyListeners();
  }

  void removeAt(int index) {
    _items.removeAt(index);
    _selectedIndexes.remove(index);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _selectedIndexes.clear();
    notifyListeners();
  }

  void toggleSelected(int index) {
    if (_selectedIndexes.contains(index)) {
      _selectedIndexes.remove(index);
    } else {
      _selectedIndexes.add(index);
    }
    notifyListeners();
  }

  int get totalSelectedPrice {
    int total = 0;
    for (var idx in _selectedIndexes) {
      if (idx < _items.length) {
        total += _items[idx]['price'] as int;
      }
    }
    return total;
  }
}

// Export a singleton instance
final CartManager cartManager = CartManager();