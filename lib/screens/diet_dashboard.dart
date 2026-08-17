// lib/screens/diet_dashboard.dart
//
// DietDashboard: body-only widget (no Scaffold/AppBar of its own) embedded
// directly into the Meal Plan page's "Diary" tab. Shows nutrition
// overview, streak/month history, one MealCard per meal, the Full
// Nutrition (micronutrient) panel, the AI analysis entry point, plus
// "Repeat Yesterday" and "Save Today as Recipe".
//
// If no UserProfile exists yet (fresh install, user hasn't been through
// the Goal screen's "Calculate My RDI" flow), this shows a friendly empty
// state instead of crashing — logging needs targets to log against.

import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/user_profile.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/ai_analysis_sheet.dart';
import '../widgets/full_nutrition_panel.dart';
import '../widgets/meal_card.dart';
import '../widgets/nutrition_overview_card.dart';
import '../widgets/save_recipe_dialog.dart';
import '../widgets/streak_month_view.dart';
import 'goal_page.dart';

class DietDashboard extends StatelessWidget {
  const DietDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final profile = appState.profile;
        return profile == null
            ? _emptyState(context)
            : _diary(context, profile, appState);
      },
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.flag_rounded, color: kWarning, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Set up your goal first',
              style: TextStyle(
                color: kTextPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'We need your calorie & macro targets before you can start '
              'logging meals. It only takes a minute.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextSecondary, fontSize: 13.5, height: 1.4),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const GoalPage()),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: kAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Set Up Your Goal', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _diary(BuildContext context, UserProfile profile, AppState appState) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _repeatYesterday(context, appState),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kAccent,
                  side: const BorderSide(color: kAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: const Text(
                  'Repeat Yesterday',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => showSaveRecipeDialog(context, appState),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kAccent,
                  side: const BorderSide(color: kAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.bookmark_add_rounded, size: 18),
                label: const Text(
                  'Save Today as Recipe',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        NutritionOverviewCard(profile: profile, appState: appState),
        const SizedBox(height: 16),
        const StreakMonthView(),
        const SizedBox(height: 16),
        const FullNutritionPanel(),
        const SizedBox(height: 22),
        const Text(
          "Today's Meals",
          style: TextStyle(
            color: kTextPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        for (final meal in MealType.values) ...[
          MealCard(meal: meal),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 10),
        const Text(
          'AI Diet Analysis',
          style: TextStyle(
            color: kTextPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const AiAnalysisButton(),
      ],
    );
  }

  void _repeatYesterday(BuildContext context, AppState appState) {
    final copied = appState.repeatYesterday();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: kCardColorLight,
        content: Text(
          copied
              ? "Copied yesterday's meals to today"
              : 'No entries logged yesterday',
          style: const TextStyle(color: kTextPrimary),
        ),
      ),
    );
  }
}
