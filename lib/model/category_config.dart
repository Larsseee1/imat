import 'package:api_test/model/imat/product.dart';
import 'package:flutter/material.dart';
 
/// A single sub-category (e.g. "Frukt", "Grönsaker") inside a sidebar category.
class SubCategoryConfig {
  final String id;
  final String name;
  final String icon;
  final List<ProductCategory> productCategories;
 
  const SubCategoryConfig({
    required this.id,
    required this.name,
    required this.icon,
    required this.productCategories,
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
      ),
      SubCategoryConfig(
        id: 'bär',
        name: 'Bär & Citrus',
        icon: '🍓',
        productCategories: [
          ProductCategory.BERRY,
          ProductCategory.CITRUS_FRUIT,
        ],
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
      ),
      SubCategoryConfig(
        id: 'pasta',
        name: 'Pasta & Ris',
        icon: '🍝',
        productCategories: [
          ProductCategory.PASTA,
          ProductCategory.POTATO_RICE,
        ],
      ),
      SubCategoryConfig(
        id: 'bakning',
        name: 'Bakning',
        icon: '🧁',
        productCategories: [ProductCategory.FLOUR_SUGAR_SALT],
      ),
      SubCategoryConfig(
        id: 'bönor',
        name: 'Bönor & Baljväxter',
        icon: '🫘',
        productCategories: [ProductCategory.POD],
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
      ),
      SubCategoryConfig(
        id: 'fisk',
        name: 'Fisk & Skaldjur',
        icon: '🐟',
        productCategories: [ProductCategory.FISH],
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
      ),
      SubCategoryConfig(
        id: 'varma',
        name: 'Varma Drycker',
        icon: '☕',
        productCategories: [ProductCategory.HOT_DRINKS],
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
      ),
      SubCategoryConfig(
        id: 'nötter',
        name: 'Nötter & Frön',
        icon: '🥜',
        productCategories: [ProductCategory.NUTS_AND_SEEDS],
      ),
    ],
  ),
];
 
