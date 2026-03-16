import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../models/menu_item_model.dart';
import '../../widgets/luxury_components.dart';
import '../../providers/menu_provider.dart';
import '../../providers/cart_provider.dart';
import 'food_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<MenuItemModel> _allItems = [];
  List<MenuItemModel> _filteredItems = [];
  MenuCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _allItems = Provider.of<MenuProvider>(context).allItems;
    _filterItems();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _filterItems();
    });
  }

  void _filterItems() {
    String query = _searchController.text.toLowerCase();

    _filteredItems = _allItems.where((item) {
      bool matchesSearch =
          item.name.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);

      bool matchesCategory =
          _selectedCategory == null || item.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void _selectCategory(MenuCategory? category) {
    setState(() {
      _selectedCategory = category;
      _filterItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Search Menu', style: LuxuryTheme.h2),
                  const SizedBox(height: 16),

                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: LuxuryTheme.pureWhite,
                      borderRadius: BorderRadius.circular(LuxuryTheme.radiusS),
                      border: Border.all(
                        color: LuxuryTheme.lightBorder,
                        width: 1,
                      ),
                      boxShadow: LuxuryTheme.softShadow,
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: LuxuryTheme.pureBlack),
                      decoration: InputDecoration(
                        hintText: 'Search for dishes...',
                        hintStyle: const TextStyle(
                          color: LuxuryTheme.mediumGray,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: LuxuryTheme.vibrantGold,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear,
                                  color: LuxuryTheme.lightGray,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Category Filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCategoryChip('All', null),
                        const SizedBox(width: 8),
                        _buildCategoryChip('Breakfast', MenuCategory.breakfast),
                        const SizedBox(width: 8),
                        _buildCategoryChip('Lunch', MenuCategory.lunch),
                        const SizedBox(width: 8),
                        _buildCategoryChip('Snacks', MenuCategory.snacks),
                        const SizedBox(width: 8),
                        _buildCategoryChip('Beverages', MenuCategory.beverages),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Results
            Expanded(
              child: _filteredItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 80,
                            color: LuxuryTheme.mediumGray.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No items found',
                            style: TextStyle(
                              color: LuxuryTheme.mediumGray,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Try a different search term',
                            style: TextStyle(
                              color: LuxuryTheme.mediumGray,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) {
                        return _buildSearchResultCard(_filteredItems[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, MenuCategory? category) {
    final isSelected = _selectedCategory == category;

    return GestureDetector(
      onTap: () => _selectCategory(category),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? LuxuryTheme.ngpBlue : LuxuryTheme.pureWhite,
          borderRadius: BorderRadius.circular(LuxuryTheme.radiusRound),
          border: Border.all(
            color: isSelected ? LuxuryTheme.ngpBlue : LuxuryTheme.lightBorder,
            width: 1,
          ),
          boxShadow: isSelected ? LuxuryTheme.softShadow : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? LuxuryTheme.pureWhite : LuxuryTheme.mediumGray,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultCard(MenuItemModel item) {
    final cartProvider = Provider.of<CartProvider>(context);
    final isInCart = cartProvider.isInCart(item.itemId);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FoodDetailScreen(menuItem: item)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: DarkCard(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Image
              Stack(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: LuxuryTheme.backgroundGray,
                      borderRadius: BorderRadius.circular(LuxuryTheme.radiusS),
                    ),
                    child: Opacity(
                      opacity: item.isAvailable ? 1.0 : 0.3,
                      child: Icon(
                        Icons.restaurant,
                        size: 40,
                        color: LuxuryTheme.ngpBlue.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                  if (!item.isAvailable)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(
                            LuxuryTheme.radiusS,
                          ),
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: LuxuryTheme.error,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'SOLD OUT',
                              style: TextStyle(
                                color: LuxuryTheme.pureBlack,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        color: LuxuryTheme.pureBlack,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      style: const TextStyle(
                        color: LuxuryTheme.mediumGray,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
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
                        const SizedBox(width: 8),
                        Text(
                          '₹${item.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: LuxuryTheme.ngpBlue,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.star, size: 14, color: LuxuryTheme.ngpBlue),
                        const SizedBox(width: 4),
                        Text(
                          item.rating.toString(),
                          style: const TextStyle(
                            color: LuxuryTheme.lightGray,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Add to Cart Button
              IconButton(
                onPressed: item.isAvailable
                    ? () {
                        cartProvider.addItem(item);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${item.name} added to cart'),
                            backgroundColor: LuxuryTheme.ngpBlue,
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    : null,
                icon: Icon(
                  !item.isAvailable
                      ? Icons.block
                      : (isInCart
                            ? Icons.check_circle
                            : Icons.add_circle_outline),
                  color: item.isAvailable
                      ? LuxuryTheme.ngpBlue
                      : LuxuryTheme.mediumGray,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

