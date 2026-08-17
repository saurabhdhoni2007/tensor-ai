// lib/models/logged_entry.dart
//
// LoggedEntry: a FoodItem logged against a MealType with a quantity
// multiplier and timestamp.

import 'enums.dart';
import 'food_item.dart';

class LoggedEntry {
  final FoodItem food;
  final MealType mealType;
  int multiplier;
  final DateTime loggedAt;

  /// True when this entry was auto-inserted by
  /// AppState.applyTemplateDayToToday rather than logged manually. Already
  /// counts toward today's totals, but MealCard shows these rows as
  /// "planned, tap to confirm" until the user acknowledges them (see
  /// AppState.confirmTemplateEntry), at which point this flips to false.
  bool fromTemplate;

  LoggedEntry({
    required this.food,
    required this.mealType,
    this.multiplier = 1,
    this.fromTemplate = false,
    DateTime? loggedAt,
  }) : loggedAt = loggedAt ?? DateTime.now();

  double get totalCalories => food.calories * multiplier;
  double get totalProtein => food.protein * multiplier;
  double get totalCarbs => food.carbs * multiplier;
  double get totalFats => food.fats * multiplier;
}
