// lib/logic/diet_analysis.dart
//
// Pure business logic for the "AI Diet Analysis" feature: no Flutter widget
// dependencies, just calculations over AppState + UserProfile. This makes
// the scoring/recommendation logic independently unit-testable.

import '../models/user_profile.dart';
import '../state/app_state.dart';

/// Computes a 0-100 goal score by averaging how close each macro/calorie
/// value is to its target (100 = exact match, penalized for both under and
/// over-shooting).
int computeGoalScore(AppState s, UserProfile p) {
  double scoreFrom(double current, double target) {
    if (target <= 0) return 100;
    final ratio = current / target;
    final diff = (1 - ratio).abs();
    return (1 - diff).clamp(0.0, 1.0) * 100;
  }

  final calorieScore = scoreFrom(s.totalCalories, p.targetCalories);
  final proteinScore = scoreFrom(s.totalProtein, p.targetProteinG);
  final carbScore = scoreFrom(s.totalCarbs, p.targetCarbG);
  final fatScore = scoreFrom(s.totalFats, p.targetFatG);

  final avg = (calorieScore + proteinScore + carbScore + fatScore) / 4;
  return avg.round().clamp(0, 100);
}

/// Holds the computed gaps (target - consumed) for each macro/calorie value.
class MacroGaps {
  final double calorieGap;
  final double proteinGap;
  final double carbGap;
  final double fatGap;

  const MacroGaps({
    required this.calorieGap,
    required this.proteinGap,
    required this.carbGap,
    required this.fatGap,
  });
}

MacroGaps computeMacroGaps(AppState s, UserProfile p) {
  return MacroGaps(
    calorieGap: p.targetCalories - s.totalCalories,
    proteinGap: p.targetProteinG - s.totalProtein,
    carbGap: p.targetCarbG - s.totalCarbs,
    fatGap: p.targetFatG - s.totalFats,
  );
}

/// Builds a plain-language nutrition summary sentence for the day.
String buildNutritionSummary(AppState s) {
  return 'You consumed ${s.totalCalories.round()} kcal, '
      '${s.totalProtein.round()}g protein, '
      '${s.totalCarbs.round()}g carbs and '
      '${s.totalFats.round()}g fat today.';
}

/// Generates smart, rule-based recommendations from the current macro gaps.
List<String> generateRecommendations(MacroGaps gaps) {
  final recommendations = <String>[];

  if (gaps.proteinGap > 10) {
    recommendations.addAll([
      'Add 200g curd for a quick 10-12g protein boost.',
      'Include 2 boiled egg whites for lean, low-calorie protein.',
      'Mix 50g roasted chana into your next snack.',
      'Stir 40g sattu into water or milk.',
    ]);
  }
  if (gaps.calorieGap < -100) {
    recommendations.addAll([
      'Reduce fried foods like samosas or pakoras for the rest of the day.',
      'Cut back on sugary beverages such as cola or sweetened lassi.',
      'Swap refined carbs (white rice, maida) for whole-grain options tomorrow.',
    ]);
  }
  if (gaps.carbGap > 30) {
    recommendations.add(
      'A banana or a bowl of poha can help close your carb gap.',
    );
  }
  if (gaps.fatGap > 10) {
    recommendations.add(
      'A handful of almonds or 2 tbsp peanut butter adds healthy fats.',
    );
  }
  if (recommendations.isEmpty) {
    recommendations.add(
      'Your intake is well balanced — keep up similar choices tomorrow.',
    );
  }

  return recommendations;
}
