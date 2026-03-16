import 'package:flutter/material.dart';
import '../models/menu_item_model.dart';

class MenuProvider with ChangeNotifier {
  List<MenuItemModel> _menuItems = [];

  MenuProvider() {
    // Initialize with demo data
    _menuItems = MenuItemModel.getDemoItems();
  }

  // Getters
  List<MenuItemModel> get allItems => List.unmodifiable(_menuItems);

  List<MenuItemModel> getAvailableItems() {
    return _menuItems.where((item) => item.isAvailable).toList();
  }

  List<MenuItemModel> getItemsByCategory(MenuCategory category) {
    return _menuItems.where((item) => item.category == category).toList();
  }

  // Admin Actions
  void addMenuItem(MenuItemModel item) {
    _menuItems.add(item);
    notifyListeners();
  }

  void updateMenuItem(MenuItemModel updatedItem) {
    final index = _menuItems.indexWhere(
      (item) => item.itemId == updatedItem.itemId,
    );
    if (index != -1) {
      _menuItems[index] = updatedItem;
      notifyListeners();
    }
  }

  void deleteMenuItem(String itemId) {
    _menuItems.removeWhere((item) => item.itemId == itemId);
    notifyListeners();
  }

  void toggleItemAvailability(String itemId) {
    final index = _menuItems.indexWhere((item) => item.itemId == itemId);
    if (index != -1) {
      _menuItems[index] = _menuItems[index].copyWith(
        isAvailable: !_menuItems[index].isAvailable,
      );
      notifyListeners();
    }
  }

  void reduceStock(String itemId, int quantity) {
    final index = _menuItems.indexWhere((item) => item.itemId == itemId);
    if (index != -1) {
      int newStock = _menuItems[index].stockCount - quantity;
      if (newStock < 0) newStock = 0;

      _menuItems[index] = _menuItems[index].copyWith(
        stockCount: newStock,
        isAvailable: newStock > 0,
      );
      notifyListeners();
    }
  }

  void updateStock(String itemId, int newQuantity) {
    final index = _menuItems.indexWhere((item) => item.itemId == itemId);
    if (index != -1) {
      _menuItems[index] = _menuItems[index].copyWith(
        stockCount: newQuantity,
        isAvailable: newQuantity > 0,
      );
      notifyListeners();
    }
  }
}
