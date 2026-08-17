// lib/models/meal_totals.dart
//
// MealTotals: aggregated macro totals for a single meal.

class MealTotals {
  final double calories;
  final double protein;
  final double carbs;
  final double fats;

  const MealTotals({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });
}
