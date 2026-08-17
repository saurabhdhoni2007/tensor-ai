// lib/models/meal_plan.dart
//
// Part 3 — Meal Plan domain models.
//
// MealPlanTemplate: an immutable, pre-authored plan a user can browse and
// adopt. Never mutated directly. There is no editable/from-scratch plan
// concept anymore — "Add to Today" (AppState.applyTemplateDayToToday)
// copies a single day's PlannedMeals straight into the diary instead.
//
// Days are keyed 1 (Monday) .. 7 (Sunday) to match DateTime.weekday.

import 'enums.dart';
import 'food_item.dart';

/// One food logged against one meal slot on one day of a plan.
class PlannedMeal {
  final MealType mealType;
  final FoodItem food;
  final int multiplier;

  const PlannedMeal({
    required this.mealType,
    required this.food,
    this.multiplier = 1,
  });

  PlannedMeal copyWith({FoodItem? food, int? multiplier}) {
    return PlannedMeal(
      mealType: mealType,
      food: food ?? this.food,
      multiplier: multiplier ?? this.multiplier,
    );
  }

  double get calories => food.calories * multiplier;
  double get protein => food.protein * multiplier;
  double get carbs => food.carbs * multiplier;
  double get fats => food.fats * multiplier;
}

/// A pre-built plan authored by us, tagged by goal + diet type so it can be
/// filtered/browsed. Immutable — adopting one clones its days into a
/// WeeklyMealPlan rather than handing out a reference to this object.
class MealPlanTemplate {
  final String id;
  final String title;
  final String description;
  final Goal goalTag;
  final DietType dietType;
  final Map<int, List<PlannedMeal>> daysOfWeek;

  const MealPlanTemplate({
    required this.id,
    required this.title,
    required this.description,
    required this.goalTag,
    required this.dietType,
    required this.daysOfWeek,
  });

  /// Average calories/day across every day defined in the template.
  double get avgDailyCalories {
    if (daysOfWeek.isEmpty) return 0;
    final total = daysOfWeek.values.fold<double>(
      0,
      (sum, meals) => sum + meals.fold(0.0, (s, m) => s + m.calories),
    );
    return total / daysOfWeek.length;
  }

  int get mealsPerDay {
    if (daysOfWeek.isEmpty) return 0;
    return (daysOfWeek.values.first).length;
  }
}

const List<String> kWeekdayShortLabels = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];
