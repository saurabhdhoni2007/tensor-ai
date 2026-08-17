// lib/models/user_profile.dart
//
// UserProfile: the person's stats + Mifflin-St Jeor derived targets.
//
// Part 2 additions:
//   - targetWeightKg / weeklyRateKg: optional "pacing" inputs. When
//     weeklyRateKg is set, targetCalories is derived from TDEE + a calorie
//     deficit/surplus for that weekly rate, instead of the flat
//     Goal.calorieMultiplier. This backs the "Calculate My RDI" flow on
//     the Goal screen.
//   - macroSplitOverride: optional manual carb/protein/fat % split (sums to
//     1.0) set by the user on the Goal screen. When present, it takes
//     precedence over the Goal-derived macro formulas below.

import 'enums.dart';

/// Average kcal per kg of body fat, used to convert a weekly rate of
/// weight change into a daily calorie surplus/deficit.
const double kCaloriesPerKg = 7700.0;

class UserProfile {
  final int age;
  final Gender gender;
  final double heightCm;
  final double weightKg;
  final Goal goal;
  final ActivityLevel activityLevel;

  /// Optional pacing inputs (Part 2 — Goal screen "Calculate My RDI").
  final double? targetWeightKg;
  final double? weeklyRateKg; // negative = losing, positive = gaining

  /// Optional direct calorie target typed into the Goal screen's Calories
  /// field. Highest precedence of all three calorie-target sources.
  final double? calorieOverride;

  /// Optional manual macro split, e.g. {'carb': 0.5, 'protein': 0.2, 'fat': 0.3}.
  /// Keys: 'carb', 'protein', 'fat'. Values should sum to 1.0.
  final Map<String, double>? macroSplitOverride;

  const UserProfile({
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.goal,
    required this.activityLevel,
    this.targetWeightKg,
    this.weeklyRateKg,
    this.calorieOverride,
    this.macroSplitOverride,
  });

  /// Mifflin-St Jeor Equation.
  double get bmr {
    final base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    return gender == Gender.male ? base + 5 : base - 161;
  }

  double get tdee => bmr * activityLevel.multiplier;

  /// Target daily calories. Uses weight-pacing when [weeklyRateKg] is set
  /// (from the Goal screen's RDI calculator); otherwise falls back to the
  /// flat multiplier tied to [goal].
  double get targetCalories {
    if (calorieOverride != null) return calorieOverride!;
    if (weeklyRateKg != null) {
      final dailyDelta = (weeklyRateKg! * kCaloriesPerKg) / 7.0;
      final result = tdee + dailyDelta;
      return result < 800 ? 800.0 : result; // safety floor
    }
    return tdee * goal.calorieMultiplier;
  }

  double get targetProteinG {
    if (macroSplitOverride != null && macroSplitOverride!['protein'] != null) {
      return (targetCalories * macroSplitOverride!['protein']!) / 4.0;
    }
    return weightKg * goal.proteinPerKg;
  }

  double get targetFatG {
    if (macroSplitOverride != null && macroSplitOverride!['fat'] != null) {
      return (targetCalories * macroSplitOverride!['fat']!) / 9.0;
    }
    return (targetCalories * 0.25) / 9.0;
  }

  double get targetCarbG {
    if (macroSplitOverride != null && macroSplitOverride!['carb'] != null) {
      return (targetCalories * macroSplitOverride!['carb']!) / 4.0;
    }
    final proteinCals = targetProteinG * 4;
    final fatCals = targetFatG * 9;
    final remaining = targetCalories - proteinCals - fatCals;
    return remaining <= 0 ? 0.0 : remaining / 4.0;
  }

  /// Current effective macro split as percentages of calories (0-1 each),
  /// whether derived from the override or from the Goal-based formulas.
  /// Handy for pre-filling the Goal screen's sliders.
  Map<String, double> get effectiveMacroSplit {
    if (macroSplitOverride != null) return macroSplitOverride!;
    final cals = targetCalories;
    if (cals <= 0) return {'carb': 0.5, 'protein': 0.2, 'fat': 0.3};
    return {
      'carb': (targetCarbG * 4) / cals,
      'protein': (targetProteinG * 4) / cals,
      'fat': (targetFatG * 9) / cals,
    };
  }

  UserProfile copyWith({
    int? age,
    Gender? gender,
    double? heightCm,
    double? weightKg,
    Goal? goal,
    ActivityLevel? activityLevel,
    double? targetWeightKg,
    double? weeklyRateKg,
    bool clearWeeklyRate = false,
    double? calorieOverride,
    bool clearCalorieOverride = false,
    Map<String, double>? macroSplitOverride,
    bool clearMacroOverride = false,
  }) {
    return UserProfile(
      age: age ?? this.age,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      goal: goal ?? this.goal,
      activityLevel: activityLevel ?? this.activityLevel,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      weeklyRateKg: clearWeeklyRate
          ? null
          : (weeklyRateKg ?? this.weeklyRateKg),
      calorieOverride: clearCalorieOverride
          ? null
          : (calorieOverride ?? this.calorieOverride),
      macroSplitOverride: clearMacroOverride
          ? null
          : (macroSplitOverride ?? this.macroSplitOverride),
    );
  }
}
