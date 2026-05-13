import 'package:api_test/model/imat/product.dart';
import 'package:flutter/material.dart';
 
/// A single sub-category (e.g. "Frukt", "Grönsaker") inside a sidebar category.
class SubCategoryConfig {
  final String id;
  final String name;
  final String icon;
  final List<ProductCategory> productCategories;
  final Color gradientStart;
  final Color gradientEnd;
 
  const SubCategoryConfig({
    required this.id,
    required this.name,
    required this.icon,
    required this.productCategories,
    required this.gradientStart,
    required this.gradientEnd,
  });
}
 
/// A top-level sidebar category (e.g. "Frukt & Grönt") that contains sub-categories.
class CategoryGroup {
  final String id;
  final String name;
  final String icon;
  final List<SubCategoryConfig> subcategories;
 
  const CategoryGroup({
    required this.id,
    required this.name,
    required this.icon,
    required this.subcategories,
  });
 
  /// All ProductCategory values belonging to this group.
  List<ProductCategory> get allProductCategories =>
      subcategories.expand((s) => s.productCategories).toList();
}
 
/// The sidebar category list – mirrors the React app's category definition.
final List<CategoryGroup> categoryGroups = [
  CategoryGroup(
    id: 'fruit',
    name: 'Frukt & Grönt',
    icon: '🍎',
    subcategories: [
      SubCategoryConfig(
        id: 'frukt',
        name: 'Frukt',
        icon: '🍊',
        productCategories: [
          ProductCategory.FRUIT,
          ProductCategory.EXOTIC_FRUIT,
          ProductCategory.MELONS,
        ],
        gradientStart: const Color(0xFFFB923C),
        gradientEnd: const Color(0xFFEA580C),
      ),
      SubCategoryConfig(
        id: 'grönsaker',
        name: 'Grönsaker',
        icon: '🥦',
        productCategories: [
          ProductCategory.VEGETABLE_FRUIT,
          ProductCategory.CABBAGE,
          ProductCategory.ROOT_VEGETABLE,
          ProductCategory.HERB,
        ],
        gradientStart: const Color(0xFF22C55E),
        gradientEnd: const Color(0xFF15803D),
      ),
      SubCategoryConfig(
        id: 'bär',
        name: 'Bär & Citrus',
        icon: '🍓',
        productCategories: [
          ProductCategory.BERRY,
          ProductCategory.CITRUS_FRUIT,
        ],
        gradientStart: const Color(0xFFF87171),
        gradientEnd: const Color(0xFFDC2626),
      ),
    ],
  ),
  CategoryGroup(
    id: 'dairy',
    name: 'Mejeri',
    icon: '🥛',
    subcategories: [
      SubCategoryConfig(
        id: 'mejeri',
        name: 'Mejeri & Ägg',
        icon: '🥛',
        productCategories: [ProductCategory.DAIRIES],
        gradientStart: const Color(0xFF7DD3FC),
        gradientEnd: const Color(0xFF0284C7),
      ),
    ],
  ),
  CategoryGroup(
    id: 'bread',
    name: 'Bröd & Skafferi',
    icon: '🍞',
    subcategories: [
      SubCategoryConfig(
        id: 'bröd',
        name: 'Bröd',
        icon: '🍞',
        productCategories: [ProductCategory.BREAD],
        gradientStart: const Color(0xFFF59E0B),
        gradientEnd: const Color(0xFFB45309),
      ),
      SubCategoryConfig(
        id: 'pasta',
        name: 'Pasta & Ris',
        icon: '🍝',
        productCategories: [
          ProductCategory.PASTA,
          ProductCategory.POTATO_RICE,
        ],
        gradientStart: const Color(0xFFFBBF24),
        gradientEnd: const Color(0xFFD97706),
      ),
      SubCategoryConfig(
        id: 'bakning',
        name: 'Bakning',
        icon: '🧁',
        productCategories: [ProductCategory.FLOUR_SUGAR_SALT],
        gradientStart: const Color(0xFFF9A8D4),
        gradientEnd: const Color(0xFFDB2777),
      ),
      SubCategoryConfig(
        id: 'bönor',
        name: 'Bönor & Baljväxter',
        icon: '🫘',
        productCategories: [ProductCategory.POD],
        gradientStart: const Color(0xFF6EE7B7),
        gradientEnd: const Color(0xFF059669),
      ),
    ],
  ),
  CategoryGroup(
    id: 'meat',
    name: 'Kött & Fisk',
    icon: '🥩',
    subcategories: [
      SubCategoryConfig(
        id: 'kött',
        name: 'Kött',
        icon: '🥩',
        productCategories: [ProductCategory.MEAT],
        gradientStart: const Color(0xFFF87171),
        gradientEnd: const Color(0xFFB91C1C),
      ),
      SubCategoryConfig(
        id: 'fisk',
        name: 'Fisk & Skaldjur',
        icon: '🐟',
        productCategories: [ProductCategory.FISH],
        gradientStart: const Color(0xFF60A5FA),
        gradientEnd: const Color(0xFF1D4ED8),
      ),
    ],
  ),
  CategoryGroup(
    id: 'drinks',
    name: 'Drycker',
    icon: '🥤',
    subcategories: [
      SubCategoryConfig(
        id: 'kalla',
        name: 'Kalla Drycker',
        icon: '🥤',
        productCategories: [ProductCategory.COLD_DRINKS],
        gradientStart: const Color(0xFF38BDF8),
        gradientEnd: const Color(0xFF0369A1),
      ),
      SubCategoryConfig(
        id: 'varma',
        name: 'Varma Drycker',
        icon: '☕',
        productCategories: [ProductCategory.HOT_DRINKS],
        gradientStart: const Color(0xFFD97706),
        gradientEnd: const Color(0xFF92400E),
      ),
    ],
  ),
  CategoryGroup(
    id: 'snacks',
    name: 'Snacks & Godis',
    icon: '🍫',
    subcategories: [
      SubCategoryConfig(
        id: 'godis',
        name: 'Godis & Choklad',
        icon: '🍫',
        productCategories: [ProductCategory.SWEET],
        gradientStart: const Color(0xFFA855F7),
        gradientEnd: const Color(0xFFDB2777),
      ),
      SubCategoryConfig(
        id: 'nötter',
        name: 'Nötter & Frön',
        icon: '🥜',
        productCategories: [ProductCategory.NUTS_AND_SEEDS],
        gradientStart: const Color(0xFFF59E0B),
        gradientEnd: const Color(0xFFB45309),
      ),
    ],
  ),
];
 