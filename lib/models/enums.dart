// lib/models/enums.dart
//
// All domain enums (Gender, Goal, ActivityLevel, MealType) plus their
// label/formula extensions. Pure data — no Flutter widget dependencies
// except IconData for MealType.icon.

import 'package:flutter/material.dart';

enum Gender { male, female }

enum Goal { fatLoss, leanBulk, muscleGain, maintenance }

enum ActivityLevel { sedentary, light, moderate, active, athlete }

enum MealType { breakfast, lunch, snacks, dinner }

/// Minimum dietary requirement a FoodItem satisfies. Ordered loosely by
/// strictness: a non-veg eater can eat anything; an egg eater can eat
/// veg+egg; a veg eater can only eat items tagged [veg]. [FoodItem.isJainSafe]
/// is a separate, stricter flag layered on top of [veg] (see food_item.dart).
enum DietType { veg, egg, nonVeg }

extension DietTypeX on DietType {
  String get label {
    switch (this) {
      case DietType.veg:
        return 'Vegetarian';
      case DietType.egg:
        return 'Eggetarian';
      case DietType.nonVeg:
        return 'Non-Veg';
    }
  }

  /// True if someone eating [this] diet can also eat a food tagged [other].
  bool canEat(DietType other) {
    const rank = {DietType.veg: 0, DietType.egg: 1, DietType.nonVeg: 2};
    return rank[other]! <= rank[this]!;
  }
}

extension GenderX on Gender {
  String get label => this == Gender.male ? 'Male' : 'Female';
}

extension GoalX on Goal {
  String get label {
    switch (this) {
      case Goal.fatLoss:
        return 'Fat Loss';
      case Goal.leanBulk:
        return 'Lean Bulk';
      case Goal.muscleGain:
        return 'Muscle Gain';
      case Goal.maintenance:
        return 'Maintenance';
    }
  }

  /// Multiplier applied to TDEE to get target daily calories.
  double get calorieMultiplier {
    switch (this) {
      case Goal.fatLoss:
        return 0.80;
      case Goal.leanBulk:
        return 1.10;
      case Goal.muscleGain:
        return 1.15;
      case Goal.maintenance:
        return 1.0;
    }
  }

  /// Grams of protein per kg of bodyweight for this goal.
  double get proteinPerKg {
    switch (this) {
      case Goal.fatLoss:
        return 2.2;
      case Goal.leanBulk:
        return 2.0;
      case Goal.muscleGain:
        return 2.2;
      case Goal.maintenance:
        return 1.8;
    }
  }
}

extension ActivityLevelX on ActivityLevel {
  String get label {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'Sedentary (little or no exercise)';
      case ActivityLevel.light:
        return 'Light (1-3 days/week)';
      case ActivityLevel.moderate:
        return 'Moderate (3-5 days/week)';
      case ActivityLevel.active:
        return 'Active (6-7 days/week)';
      case ActivityLevel.athlete:
        return 'Athlete (2x/day training)';
    }
  }

  double get multiplier {
    switch (this) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.light:
        return 1.375;
      case ActivityLevel.moderate:
        return 1.55;
      case ActivityLevel.active:
        return 1.725;
      case ActivityLevel.athlete:
        return 1.9;
    }
  }
}

extension MealTypeX on MealType {
  String get label {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.snacks:
        return 'Snacks';
      case MealType.dinner:
        return 'Dinner';
    }
  }

  IconData get icon {
    switch (this) {
      case MealType.breakfast:
        return Icons.free_breakfast_rounded;
      case MealType.lunch:
        return Icons.lunch_dining_rounded;
      case MealType.snacks:
        return Icons.cookie_rounded;
      case MealType.dinner:
        return Icons.dinner_dining_rounded;
    }
  }
}
