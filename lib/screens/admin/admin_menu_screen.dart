import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../models/menu_item_model.dart';
import '../../providers/menu_provider.dart';
import 'admin_category_menu_screen.dart';

class AdminMenuScreen extends StatelessWidget {
  const AdminMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Menu Management',
                    style: TextStyle(
                      color: LuxuryTheme.ngpBlue,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Configure categories and availability',
                    style: TextStyle(
                      color: LuxuryTheme.mediumGray,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Category Grid (Mirrors Student Theme)
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: constraints.maxWidth > 600 ? 1.0 : 0.85,
                    children: [
                      _buildCategoryCard(
                        context,
                        'Breakfast',
                        Icons.bakery_dining,
                        MenuCategory.breakfast,
                        const Color(0xFF4CAF50),
                      ),
                      _buildCategoryCard(
                        context,
                        'Lunch',
                        Icons.lunch_dining,
                        MenuCategory.lunch,
                        const Color(0xFFFF9800),
                      ),
                      _buildCategoryCard(
                        context,
                        'Snacks',
                        Icons.fastfood,
                        MenuCategory.snacks,
                        const Color(0xFFE91E63),
                      ),
                      _buildCategoryCard(
                        context,
                        'Beverages',
                        Icons.local_cafe,
                        MenuCategory.beverages,
                        const Color(0xFF2196F3),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemDialog(
          context,
          Provider.of<MenuProvider>(context, listen: false),
        ),
        backgroundColor: LuxuryTheme.ngpBlue,
        foregroundColor: LuxuryTheme.pureWhite,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Item',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context, MenuProvider menuProvider) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final descController = TextEditingController();
    final stockController = TextEditingController(text: '50');
    MenuCategory selectedCategory = MenuCategory.snacks;
    bool isVeg = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: LuxuryTheme.pureWhite,
          title: const Text(
            'Add New Item',
            style: TextStyle(color: LuxuryTheme.pureBlack),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(nameController, 'Item Name'),
                _buildTextField(priceController, 'Price', isNumber: true),
                _buildTextField(
                  stockController,
                  'Initial Stock',
                  isNumber: true,
                ),
                _buildTextField(descController, 'Description'),
                const SizedBox(height: 16),
                DropdownButtonFormField<MenuCategory>(
                  initialValue: selectedCategory,
                  dropdownColor: LuxuryTheme.pureWhite,
                  style: const TextStyle(color: LuxuryTheme.pureBlack),
                  decoration: _inputDecoration('Category'),
                  items: MenuCategory.values.map((cat) {
                    return DropdownMenuItem(
                      value: cat,
                      child: Text(cat.toString().split('.').last.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedCategory = val!),
                ),
                SwitchListTile(
                  title: const Text(
                    'Vegetarian',
                    style: TextStyle(color: LuxuryTheme.pureBlack),
                  ),
                  value: isVeg,
                  onChanged: (val) => setState(() => isVeg = val),
                  activeThumbColor: LuxuryTheme.success,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LuxuryTheme.ngpBlue,
              ),
              onPressed: () {
                if (nameController.text.isEmpty ||
                    priceController.text.isEmpty) {
                  return;
                }

                final newItem = MenuItemModel(
                  itemId: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  category: selectedCategory,
                  price: double.parse(priceController.text),
                  description: descController.text,
                  isVeg: isVeg,
                  stockCount: int.parse(stockController.text),
                  createdAt: DateTime.now(),
                );

                menuProvider.addMenuItem(newItem);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Item added successfully')),
                );
              },
              child: const Text(
                'Add Item',
                style: TextStyle(color: LuxuryTheme.pureWhite),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: LuxuryTheme.pureBlack),
        decoration: _inputDecoration(label),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: LuxuryTheme.mediumGray),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: LuxuryTheme.lightBorder),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: LuxuryTheme.ngpBlue),
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    String title,
    IconData icon,
    MenuCategory category,
    Color accentColor,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdminCategoryMenuScreen(category: category),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: LuxuryTheme.pureWhite,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.1),
            width: 1.5,
          ),
          boxShadow: LuxuryTheme.softShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withValues(alpha: 0.1),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: Icon(icon, size: 40, color: accentColor),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                color: LuxuryTheme.pureBlack,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
