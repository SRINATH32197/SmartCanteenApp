import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/menu_provider.dart';
import '../../models/menu_item_model.dart';
import '../../services/admin_logger.dart';
import '../../models/user_model.dart';
import '../../models/admin_action.dart';

class InventoryStatusScreen extends StatefulWidget {
  const InventoryStatusScreen({super.key});

  @override
  State<InventoryStatusScreen> createState() => _InventoryStatusScreenState();
}

class _InventoryStatusScreenState extends State<InventoryStatusScreen> {
  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);
    final items = menuProvider.allItems;

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Inventory Status'),
        backgroundColor: LuxuryTheme.pureWhite,
        foregroundColor: LuxuryTheme.pureBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: LuxuryTheme.ngpBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'No menu items found',
                style: TextStyle(color: LuxuryTheme.lightGray),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return _buildInventoryCard(context, items[index], menuProvider);
              },
            ),
    );
  }

  Widget _buildInventoryCard(
    BuildContext context,
    MenuItemModel item,
    MenuProvider menuProvider,
  ) {
    final stockLabel = _getStockLabel(item.stockCount);
    final color = _getStockColor(stockLabel);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuxuryTheme.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LuxuryTheme.lightBorder),
        boxShadow: LuxuryTheme.softShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              border: Border.all(
                color: item.isVeg ? Colors.green : Colors.red,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Icon(
              Icons.circle,
              size: 6,
              color: item.isVeg ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Qty: ${item.stockCount}',
                  style: const TextStyle(
                    color: LuxuryTheme.mediumGray,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color),
                ),
                child: Text(
                  stockLabel,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _showRestockDialog(context, item, menuProvider),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'UPDATE STOCK',
                    style: TextStyle(
                      color: LuxuryTheme.ngpBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showRestockDialog(
    BuildContext context,
    MenuItemModel item,
    MenuProvider menuProvider,
  ) {
    final controller = TextEditingController(text: item.stockCount.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LuxuryTheme.pureWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Update ${item.name}',
          style: const TextStyle(color: LuxuryTheme.pureBlack),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter new stock level:',
              style: TextStyle(color: LuxuryTheme.lightGray, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(color: LuxuryTheme.pureBlack),
              decoration: InputDecoration(
                filled: true,
                fillColor: LuxuryTheme.charcoal,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(
                  Icons.inventory_2,
                  color: LuxuryTheme.vibrantGold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: LuxuryTheme.mediumGray),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final newStock = int.tryParse(controller.text);
              if (newStock != null) {
                menuProvider.updateStock(item.itemId, newStock);

                // Log the action
                Provider.of<AdminLogger>(context, listen: false).logAction(
                  admin: User(
                    userId: 'ADMIN_001',
                    name: 'Admin',
                    collegeId: 'ADMIN',
                    phone: '',
                    role: UserRole.admin,
                    createdAt: DateTime.now(),
                  ),
                  actionType: AdminActionType
                      .enabledMenuItem, // Reusing enabled as restock
                  targetId: item.itemId,
                  details: {'newStock': newStock, 'prevStock': item.stockCount},
                );

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Updated ${item.name} stock to $newStock'),
                    backgroundColor: LuxuryTheme.success,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: LuxuryTheme.ngpBlue,
              foregroundColor: LuxuryTheme.pureWhite,
            ),
            child: const Text('UPDATE'),
          ),
        ],
      ),
    );
  }

  String _getStockLabel(int quantity) {
    if (quantity <= 0) return 'Out';
    if (quantity <= 10) return 'Low';
    return 'Available';
  }

  Color _getStockColor(String stock) {
    switch (stock) {
      case 'Available':
        return LuxuryTheme.success;
      case 'Low':
        return LuxuryTheme.warning;
      case 'Out':
        return LuxuryTheme.error;
      default:
        return LuxuryTheme.mediumGray;
    }
  }
}
