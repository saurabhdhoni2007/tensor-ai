// lib/widgets/nutrition_overview_card.dart
//
// The card at the top of the Diet dashboard: Target/Consumed/Remaining
// stats plus animated macro progress bars.

import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import 'common_widgets.dart';

class NutritionOverviewCard extends StatelessWidget {
  final UserProfile profile;
  final AppState appState;

  const NutritionOverviewCard({
    super.key,
    required this.profile,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = profile.targetCalories - appState.totalCalories;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatColumn(
                label: 'Target',
                value: '${profile.targetCalories.round()}',
                unit: 'kcal',
                color: kTextPrimary,
              ),
              StatColumn(
                label: 'Consumed',
                value: '${appState.totalCalories.round()}',
                unit: 'kcal',
                color: kTextPrimary,
              ),
              StatColumn(
                label: 'Remaining',
                value: '${remaining.round()}',
                unit: 'kcal',
                color: remaining < 0 ? kAccent : kSuccess,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          const SizedBox(height: 20),
          AnimatedMacroBar(
            label: 'Calories',
            current: appState.totalCalories,
            target: profile.targetCalories,
            unit: 'kcal',
            color: kAccent,
          ),
          const SizedBox(height: 14),
          AnimatedMacroBar(
            label: 'Protein',
            current: appState.totalProtein,
            target: profile.targetProteinG,
            unit: 'g',
            color: kSuccess,
          ),
          const SizedBox(height: 14),
          AnimatedMacroBar(
            label: 'Carbs',
            current: appState.totalCarbs,
            target: profile.targetCarbG,
            unit: 'g',
            color: kWarning,
          ),
          const SizedBox(height: 14),
          AnimatedMacroBar(
            label: 'Fat',
            current: appState.totalFats,
            target: profile.targetFatG,
            unit: 'g',
            color: kFatColor,
          ),
        ],
      ),
    );
  }
}
