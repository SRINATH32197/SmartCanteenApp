enum MenuCategory { breakfast, lunch, snacks, beverages }

class MenuItemModel {
  final String itemId;
  final String name;
  final MenuCategory category;
  final double price;
  final String description;
  final String longDescription;
  final String imageUrl;
  final bool isAvailable;
  final int preparationTime;
  final bool isVeg;
  final DateTime createdAt;
  final List<String> ingredients;
  final List<String> allergens;
  final double rating;
  final int reviewCount;
  final int stockCount;

  MenuItemModel({
    required this.itemId,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    this.longDescription = '',
    this.imageUrl = '',
    this.isAvailable = true,
    this.preparationTime = 10,
    this.isVeg = true,
    required this.createdAt,
    this.ingredients = const [],
    this.allergens = const [],
    this.rating = 4.5,
    this.reviewCount = 0,
    this.stockCount = 50,
  });

  MenuItemModel copyWith({
    String? itemId,
    String? name,
    MenuCategory? category,
    double? price,
    String? description,
    String? longDescription,
    String? imageUrl,
    bool? isAvailable,
    int? preparationTime,
    bool? isVeg,
    DateTime? createdAt,
    List<String>? ingredients,
    List<String>? allergens,
    double? rating,
    int? reviewCount,
    int? stockCount,
  }) {
    return MenuItemModel(
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      description: description ?? this.description,
      longDescription: longDescription ?? this.longDescription,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      preparationTime: preparationTime ?? this.preparationTime,
      isVeg: isVeg ?? this.isVeg,
      createdAt: createdAt ?? this.createdAt,
      ingredients: ingredients ?? this.ingredients,
      allergens: allergens ?? this.allergens,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      stockCount: stockCount ?? this.stockCount,
    );
  }

  factory MenuItemModel.empty() {
    return MenuItemModel(
      itemId: '',
      name: '',
      category: MenuCategory.snacks,
      price: 0,
      description: '',
      createdAt: DateTime.now(),
    );
  }

  // Demo data
  static List<MenuItemModel> getDemoItems() {
    return [
      MenuItemModel(
        itemId: '1',
        name: 'Chicken Tikka',
        category: MenuCategory.lunch,
        price: 180,
        description: 'Spicy grilled chicken with aromatic spices',
        longDescription:
            'Tender chicken pieces marinated in yogurt and spices, grilled to perfection',
        isVeg: false,
        rating: 4.5,
        reviewCount: 120,
        preparationTime: 15,
        createdAt: DateTime.now(),
        ingredients: ['Chicken', 'Yogurt', 'Spices', 'Lemon'],
        allergens: ['Dairy'],
      ),
      MenuItemModel(
        itemId: '2',
        name: 'Paneer Butter Masala',
        category: MenuCategory.lunch,
        price: 150,
        description: 'Creamy paneer curry with rich tomato gravy',
        longDescription:
            'Soft paneer cubes cooked in a rich, creamy tomato-based gravy',
        isVeg: true,
        rating: 4.7,
        reviewCount: 95,
        preparationTime: 12,
        createdAt: DateTime.now(),
        ingredients: ['Paneer', 'Tomato', 'Cream', 'Butter', 'Spices'],
        allergens: ['Dairy'],
      ),
      MenuItemModel(
        itemId: '3',
        name: 'Masala Dosa',
        category: MenuCategory.breakfast,
        price: 80,
        description: 'Crispy dosa with spiced potato filling',
        longDescription:
            'Traditional South Indian crispy crepe filled with spiced mashed potatoes',
        isVeg: true,
        rating: 4.6,
        reviewCount: 150,
        preparationTime: 10,
        createdAt: DateTime.now(),
        ingredients: ['Rice', 'Lentils', 'Potato', 'Spices'],
        allergens: [],
      ),
      MenuItemModel(
        itemId: '4',
        name: 'Veg Biryani',
        category: MenuCategory.lunch,
        price: 120,
        description: 'Fragrant rice with mixed vegetables',
        longDescription:
            'Aromatic basmati rice cooked with fresh vegetables and traditional spices',
        isVeg: true,
        rating: 4.4,
        reviewCount: 88,
        preparationTime: 20,
        createdAt: DateTime.now(),
        ingredients: ['Rice', 'Mixed Vegetables', 'Spices', 'Herbs'],
        allergens: [],
      ),
      MenuItemModel(
        itemId: '5',
        name: 'Samosa',
        category: MenuCategory.snacks,
        price: 30,
        description: 'Crispy fried pastry with spiced filling',
        longDescription:
            'Golden crispy pastry filled with spiced potatoes and peas',
        isVeg: true,
        rating: 4.3,
        reviewCount: 200,
        preparationTime: 5,
        createdAt: DateTime.now(),
        ingredients: ['Flour', 'Potato', 'Peas', 'Spices'],
        allergens: ['Gluten'],
      ),
      MenuItemModel(
        itemId: '6',
        name: 'Masala Chai',
        category: MenuCategory.beverages,
        price: 20,
        description: 'Traditional Indian spiced tea',
        longDescription:
            'Aromatic tea brewed with milk, sugar, and traditional Indian spices',
        isVeg: true,
        rating: 4.8,
        reviewCount: 300,
        preparationTime: 5,
        createdAt: DateTime.now(),
        ingredients: ['Tea', 'Milk', 'Sugar', 'Spices'],
        allergens: ['Dairy'],
      ),
    ];
  }
}
