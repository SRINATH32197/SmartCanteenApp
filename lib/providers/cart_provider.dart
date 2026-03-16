import 'package:flutter/material.dart';
import '../../models/menu_item_model.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;
  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalAmount => _items.fold(
    0,
    (sum, item) => sum + (item.menuItem.price * item.quantity),
  );

  void addItem(MenuItemModel menuItem) {
    final existingIndex = _items.indexWhere(
      (item) => item.menuItem.itemId == menuItem.itemId,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(menuItem: menuItem, quantity: 1));
    }

    notifyListeners();
  }

  void removeItem(String itemId) {
    _items.removeWhere((item) => item.menuItem.itemId == itemId);
    notifyListeners();
  }

  void updateQuantity(String itemId, int quantity) {
    final index = _items.indexWhere((item) => item.menuItem.itemId == itemId);
    if (index >= 0) {
      if (quantity > 0) {
        _items[index].quantity = quantity;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  bool isInCart(String itemId) {
    return _items.any((item) => item.menuItem.itemId == itemId);
  }

  int getItemQuantity(String itemId) {
    final item = _items.firstWhere(
      (item) => item.menuItem.itemId == itemId,
      orElse: () => CartItem(menuItem: MenuItemModel.empty(), quantity: 0),
    );
    return item.quantity;
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

class CartItem {
  final MenuItemModel menuItem;
  int quantity;

  CartItem({required this.menuItem, required this.quantity});
}
