// lib/screens/diet_hub_page.dart
//
// DietHubPage: the Diet tab's landing screen once a UserProfile exists.
// Shows three entry points — Meal Plan, My Recipes, Goal — each pushed as
// its own screen. This replaces DietDashboard as the tab's default body;
// DietDashboard now lives inside the Meal Plan page's "Diary" tab.

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/hub_nav_card.dart';
import 'goal_page.dart';
import 'meal_plan_page.dart';
import 'recipes_page.dart';

class DietHubPage extends StatelessWidget {
  const DietHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: const Text(
          'Diet',
          style: TextStyle(
            color: kTextPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: appState,
          builder: (context, _) {
            final hasProfile = appState.profile != null;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                if (!hasProfile) ...[
                  _setupPrompt(context),
                  const SizedBox(height: 20),
                ],
                Text(
                  'Today\'s Snapshot',
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _snapshotStrip(appState),
                const SizedBox(height: 26),
                const Text(
                  'Plan & Track',
                  style: TextStyle(
                    color: kTextPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                HubNavCard(
                  title: 'Meal Plan',
                  subtitle: 'Browse plans or build your own weekly menu',
                  icon: Icons.event_note_rounded,
                  accentColor: kAccent,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MealPlanPage()),
                  ),
                ),
                const SizedBox(height: 12),
                HubNavCard(
                  title: 'My Recipes',
                  subtitle: 'Save your own recipes with auto-computed macros',
                  icon: Icons.menu_book_rounded,
                  accentColor: kFatColor,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RecipesPage()),
                  ),
                ),
                const SizedBox(height: 12),
                HubNavCard(
                  title: 'Goal',
                  subtitle: hasProfile
                      ? 'Calorie target & macronutrient split'
                      : 'Set up your profile & calculate your targets',
                  icon: Icons.track_changes_rounded,
                  accentColor: kWarning,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const GoalPage()),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _setupPrompt(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWarning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kWarning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.flag_rounded, color: kWarning, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Set up your profile',
                  style: TextStyle(
                    color: kTextPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Calculate your calorie & macro targets to start tracking.',
                  style: TextStyle(color: kTextSecondary, fontSize: 12.5, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GoalPage()),
            ),
            child: const Text(
              'Set Up',
              style: TextStyle(color: kWarning, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _snapshotStrip(AppState appState) {
    final profile = appState.profile;
    final target = profile?.targetCalories.round() ?? 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _snapshotStat('Eaten', appState.totalCalories.round().toString()),
          _snapshotStat('Target', target.toString()),
          _snapshotStat('Protein', '${appState.totalProtein.round()}g'),
          _snapshotStat('Carbs', '${appState.totalCarbs.round()}g'),
        ],
      ),
    );
  }

  Widget _snapshotStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: kTextPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: kTextSecondary, fontSize: 11)),
      ],
    );
  }
}
