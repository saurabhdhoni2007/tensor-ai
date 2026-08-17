// lib/models/food_item.dart
//
// FoodItem: a single entry in the food database.
//
// Part 3 additions:
//   - dietType: the minimum diet a person needs to follow to eat this item
//     (see DietType.canEat in enums.dart). Defaults to DietType.veg for any
//     item that doesn't set it explicitly (e.g. custom/recipe-derived items).
//   - isJainSafe: stricter flag layered on top of dietType.veg — true only
//     for items with no onion/garlic/root vegetables. Always false for
//     egg/nonVeg items regardless of what's passed in.
//
// Part 5c/5d additions:
//   - isCustom + per100*/baseGrams: items created via AddCustomFoodPage
//     store their per-100g/100ml macros so the serving size can be changed
//     later and macros recomputed, instead of only storing one baked-in
//     serving. DB/recipe-derived items leave these null.
//   - Micronutrients (all nullable): populated for custom foods that choose
//     to fill them in; absent for most seed DB items until backfilled.
//     Surfaced via FullNutritionPanel, gated behind AppState.isPremium.

import 'enums.dart';

class FoodItem {
  final String name;
  final String brandOrSource;
  final String servingSize;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final String category;
  final bool popular;
  final DietType dietType;
  final bool isJainSafe;

  final bool isCustom;
  final double? per100Calories;
  final double? per100Protein;
  final double? per100Carbs;
  final double? per100Fats;
  final double? baseGrams;

  final double? fiberG;
  final double? sugarG;
  final double? sodiumMg;
  final double? ironMg;
  final double? calciumMg;
  final double? vitaminCMg;
  final double? vitaminDMcg;
  final double? vitaminB12Mcg;

  const FoodItem({
    required this.name,
    required this.brandOrSource,
    required this.servingSize,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.category,
    this.popular = false,
    this.dietType = DietType.veg,
    this.isJainSafe = false,
    this.isCustom = false,
    this.per100Calories,
    this.per100Protein,
    this.per100Carbs,
    this.per100Fats,
    this.baseGrams,
    this.fiberG,
    this.sugarG,
    this.sodiumMg,
    this.ironMg,
    this.calciumMg,
    this.vitaminCMg,
    this.vitaminDMcg,
    this.vitaminB12Mcg,
  }) : assert(
         dietType == DietType.veg || !isJainSafe,
         'isJainSafe can only be true for DietType.veg items',
       );

  /// True if at least one micronutrient field has a value — used to decide
  /// whether FullNutritionPanel has anything to show for this item.
  bool get hasMicronutrientData =>
      fiberG != null ||
      sugarG != null ||
      sodiumMg != null ||
      ironMg != null ||
      calciumMg != null ||
      vitaminCMg != null ||
      vitaminDMcg != null ||
      vitaminB12Mcg != null;

  FoodItem copyWith({
    String? name,
    String? brandOrSource,
    String? servingSize,
    double? calories,
    double? protein,
    double? carbs,
    double? fats,
    String? category,
    bool? popular,
    DietType? dietType,
    bool? isJainSafe,
  }) {
    return FoodItem(
      name: name ?? this.name,
      brandOrSource: brandOrSource ?? this.brandOrSource,
      servingSize: servingSize ?? this.servingSize,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      category: category ?? this.category,
      popular: popular ?? this.popular,
      dietType: dietType ?? this.dietType,
      isJainSafe: isJainSafe ?? this.isJainSafe,
      isCustom: isCustom,
      per100Calories: per100Calories,
      per100Protein: per100Protein,
      per100Carbs: per100Carbs,
      per100Fats: per100Fats,
      baseGrams: baseGrams,
      fiberG: fiberG,
      sugarG: sugarG,
      sodiumMg: sodiumMg,
      ironMg: ironMg,
      calciumMg: calciumMg,
      vitaminCMg: vitaminCMg,
      vitaminDMcg: vitaminDMcg,
      vitaminB12Mcg: vitaminB12Mcg,
    );
  }
}
