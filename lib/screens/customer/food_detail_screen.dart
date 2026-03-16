import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/menu_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../config/theme_config.dart';
import '../../widgets/luxury_components.dart';

/// Food Detail Screen - Matches Reference Design
class FoodDetailScreen extends StatefulWidget {
  final MenuItemModel menuItem;

  const FoodDetailScreen({super.key, required this.menuItem});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  int _quantity = 1;

  void _addToCart() {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    for (int i = 0; i < _quantity; i++) {
      cartProvider.addItem(widget.menuItem);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added $_quantity x ${widget.menuItem.name} to cart'),
        backgroundColor: LuxuryTheme.success,
        duration: const Duration(seconds: 2),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final screenWidth = size.width;

    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: screenHeight * 0.35,
            pinned: true,
            backgroundColor: LuxuryTheme.charcoal,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: LuxuryTheme.pureBlack.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: LuxuryTheme.white),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LuxuryTheme.darkGradient,
                ),
                child: Center(
                  child: FoodImage(
                    imageUrl: widget.menuItem.imageUrl,
                    size: screenWidth * 0.5,
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Food Name and Price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.menuItem.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: LuxuryTheme.pureBlack,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: widget.menuItem.isVeg
                                      ? Colors.green
                                      : Colors.red,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Icon(
                                Icons.circle,
                                size: 12,
                                color: widget.menuItem.isVeg
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${widget.menuItem.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: LuxuryTheme.vibrantGold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Rating and Prep Time
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: LuxuryTheme.charcoal,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: LuxuryTheme.vibrantGold,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.menuItem.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: LuxuryTheme.pureBlack,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              ' (${widget.menuItem.reviewCount})',
                              style: const TextStyle(
                                color: LuxuryTheme.lightGray,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: LuxuryTheme.charcoal,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 16,
                              color: LuxuryTheme.vibrantGold,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.menuItem.preparationTime} min',
                              style: const TextStyle(
                                color: LuxuryTheme.pureBlack,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Description
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: LuxuryTheme.ngpBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.menuItem.longDescription.isNotEmpty
                        ? widget.menuItem.longDescription
                        : widget.menuItem.description,
                    style: const TextStyle(
                      fontSize: 15,
                      color: LuxuryTheme.pureBlack,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Ingredients
                  if (widget.menuItem.ingredients.isNotEmpty) ...[
                    const Text(
                      'Ingredients',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: LuxuryTheme.ngpBlue,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.menuItem.ingredients.map((ingredient) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: LuxuryTheme.charcoal,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: LuxuryTheme.vibrantGold.withValues(
                                alpha: 0.1,
                              ),
                            ),
                          ),
                          child: Text(
                            ingredient,
                            style: const TextStyle(
                              color: LuxuryTheme.pureBlack,
                              fontSize: 13,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Allergens
                  if (widget.menuItem.allergens.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.orange,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Allergen Information',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Contains: ${widget.menuItem.allergens.join(", ")}',
                            style: const TextStyle(
                              color: LuxuryTheme.lightGray,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: LuxuryTheme.pureWhite,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Quantity Selector
              QuantitySelector(
                quantity: _quantity,
                onIncrement: () => setState(() => _quantity++),
                onDecrement: () {
                  if (_quantity > 1) setState(() => _quantity--);
                },
              ),
              const SizedBox(width: 16),

              // Add to Cart Button
              Expanded(
                child: GoldButton(
                  text:
                      'ADD TO CART • ₹${(widget.menuItem.price * _quantity).toStringAsFixed(0)}',
                  onPressed: widget.menuItem.isAvailable ? _addToCart : () {},
                  icon: Icons.shopping_cart,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
