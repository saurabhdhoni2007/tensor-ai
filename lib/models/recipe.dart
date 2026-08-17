// lib/models/recipe.dart
//
// Part 4 — My Recipes domain models.
//
// A Recipe is built from RecipeIngredients (existing FoodItems — from the
// seed DB or the user's custom foods — scaled by a quantity multiplier).
// Totals and per-serving macros are computed, never stored, so editing an
// ingredient's quantity always keeps the recipe's numbers correct.

import 'food_item.dart';

/// One ingredient line: a reference FoodItem plus how many of its listed
/// servings go into the recipe (e.g. 1.5 servings of "Curd (Dahi)").
class RecipeIngredient {
  final FoodItem food;
  final double quantityMultiplier;

  const RecipeIngredient({
    required this.food,
    this.quantityMultiplier = 1,
  });

  RecipeIngredient copyWith({FoodItem? food, double? quantityMultiplier}) {
    return RecipeIngredient(
      food: food ?? this.food,
      quantityMultiplier: quantityMultiplier ?? this.quantityMultiplier,
    );
  }

  double get calories => food.calories * quantityMultiplier;
  double get protein => food.protein * quantityMultiplier;
  double get carbs => food.carbs * quantityMultiplier;
  double get fats => food.fats * quantityMultiplier;
}

class Recipe {
  final String id;
  final String name;
  final String? photoPath;
  final List<String> steps;
  final List<RecipeIngredient> ingredients;
  final int servings;

  const Recipe({
    required this.id,
    required this.name,
    this.photoPath,
    required this.steps,
    required this.ingredients,
    required this.servings,
  });

  double get totalCalories =>
      ingredients.fold(0.0, (s, i) => s + i.calories);
  double get totalProtein => ingredients.fold(0.0, (s, i) => s + i.protein);
  double get totalCarbs => ingredients.fold(0.0, (s, i) => s + i.carbs);
  double get totalFats => ingredients.fold(0.0, (s, i) => s + i.fats);

  double get caloriesPerServing => servings <= 0 ? 0 : totalCalories / servings;
  double get proteinPerServing => servings <= 0 ? 0 : totalProtein / servings;
  double get carbsPerServing => servings <= 0 ? 0 : totalCarbs / servings;
  double get fatsPerServing => servings <= 0 ? 0 : totalFats / servings;

  /// Converts this recipe into a loggable FoodItem sized to one serving —
  /// used by "Log this" on RecipeDetailPage, which just calls
  /// AppState.addFood(meal, recipe.asFoodItem()).
  FoodItem asFoodItem() => FoodItem(
        name: name,
        brandOrSource: 'My Recipes',
        servingSize: '1 serving (of $servings)',
        calories: caloriesPerServing,
        protein: proteinPerServing,
        carbs: carbsPerServing,
        fats: fatsPerServing,
        category: 'Custom Recipe',
      );

  Recipe copyWith({
    String? name,
    String? photoPath,
    bool clearPhoto = false,
    List<String>? steps,
    List<RecipeIngredient>? ingredients,
    int? servings,
  }) {
    return Recipe(
      id: id,
      name: name ?? this.name,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      steps: steps ?? this.steps,
      ingredients: ingredients ?? this.ingredients,
      servings: servings ?? this.servings,
    );
  }
}
