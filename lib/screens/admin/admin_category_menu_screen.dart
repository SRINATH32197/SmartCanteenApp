import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../models/menu_item_model.dart';
import '../../providers/menu_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_logger.dart';
import '../../models/admin_action.dart';

class AdminCategoryMenuScreen extends StatelessWidget {
  final MenuCategory category;

  const AdminCategoryMenuScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);
    final adminLogger = Provider.of<AdminLogger>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final items = menuProvider.getItemsByCategory(category);

    String categoryName = category.toString().split('.').last;
    categoryName = categoryName[0].toUpperCase() + categoryName.substring(1);

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: Text('Manage $categoryName'),
        backgroundColor: LuxuryTheme.pureWhite,
        foregroundColor: LuxuryTheme.pureBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: LuxuryTheme.ngpBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: items.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return _buildAdminFoodCard(
                  context,
                  items[index],
                  menuProvider,
                  adminLogger,
                  authProvider.currentUser,
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'No items in this category',
        style: TextStyle(color: LuxuryTheme.lightGray),
      ),
    );
  }

  Widget _buildAdminFoodCard(
    BuildContext context,
    MenuItemModel item,
    MenuProvider menuProvider,
    AdminLogger adminLogger,
    dynamic currentUser,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: LuxuryTheme.pureWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: item.isAvailable
              ? LuxuryTheme.lightBorder
              : LuxuryTheme.error.withValues(alpha: 0.3),
        ),
        boxShadow: LuxuryTheme.softShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Minimal Image Placeholder
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: LuxuryTheme.backgroundGray,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.restaurant,
                    color: LuxuryTheme.ngpBlue.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(width: 16),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: TextStyle(
                          color: item.isAvailable
                              ? LuxuryTheme.pureBlack
                              : LuxuryTheme.mediumGray,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: item.isAvailable
                              ? null
                              : TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${item.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: LuxuryTheme.ngpBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Manual Controls (Simplified)
                Column(
                  children: [
                    Switch(
                      value: item.isAvailable,
                      onChanged: (value) {
                        menuProvider.toggleItemAvailability(item.itemId);
                        if (currentUser != null) {
                          adminLogger.logAction(
                            admin: currentUser,
                            actionType: value
                                ? AdminActionType.enabledMenuItem
                                : AdminActionType.disabledMenuItem,
                            targetId: item.itemId,
                            details: {'itemName': item.name},
                          );
                        }
                      },
                      activeThumbColor: LuxuryTheme.success,
                      activeTrackColor: LuxuryTheme.success.withValues(
                        alpha: 0.3,
                      ),
                    ),
                    const Text(
                      'Available',
                      style: TextStyle(
                        color: LuxuryTheme.lightGray,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Action Buttons
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: LuxuryTheme.backgroundGray,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(Icons.edit_outlined, 'Edit Price', () {
                  // TODO: Implement Edit
                }),
                _buildActionButton(Icons.delete_outline, 'Remove', () {
                  _showDeleteConfirm(context, item, menuProvider);
                }, color: LuxuryTheme.error),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color color = LuxuryTheme.lightGray,
  }) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: color, size: 18),
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
    );
  }

  void _showDeleteConfirm(
    BuildContext context,
    MenuItemModel item,
    MenuProvider menuProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LuxuryTheme.pureWhite,
        title: const Text(
          'Delete Item',
          style: TextStyle(color: LuxuryTheme.pureBlack),
        ),
        content: Text('Remove ${item.name} from the menu?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              menuProvider.deleteMenuItem(item.itemId);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: LuxuryTheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

