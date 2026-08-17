// lib/widgets/meal_card.dart
//
// MealCard: one card per MealType on the Diary, showing logged entries,
// macro totals, a "Save to Recipe" action, and an "Add Food" button that
// opens FoodSearchPage.
//
// Entries tagged fromTemplate (auto-inserted by
// AppState.applyTemplateDayToToday) are shown first as "planned, tap to
// confirm" rows — tapping one calls AppState.confirmTemplateEntry, which
// just clears the tag (they already count toward totals either way).

import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/logged_entry.dart';
import '../screens/food_search_page.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import 'common_widgets.dart';
import 'save_recipe_dialog.dart';

class MealCard extends StatelessWidget {
  final MealType meal;
  const MealCard({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final totals = appState.mealTotals(meal);
    final entries = appState.mealLogs[meal]!;
    final plannedEntries = entries.where((e) => e.fromTemplate).toList();
    final loggedEntries = entries.where((e) => !e.fromTemplate).toList();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: kAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(meal.icon, color: kAccent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  meal.label,
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${totals.calories.round()} kcal',
                style: const TextStyle(color: kTextSecondary, fontSize: 13),
              ),
              if (entries.isNotEmpty)
                IconButton(
                  tooltip: 'Save to Recipe',
                  icon: const Icon(
                    Icons.bookmark_add_outlined,
                    color: kTextSecondary,
                    size: 20,
                  ),
                  onPressed: () => showSaveRecipeDialog(
                    context,
                    appState,
                    meal: meal,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              MacroTag(label: 'P ${totals.protein.round()}g', color: kAccent),
              const SizedBox(width: 8),
              MacroTag(label: 'C ${totals.carbs.round()}g', color: kSuccess),
              const SizedBox(width: 8),
              MacroTag(label: 'F ${totals.fats.round()}g', color: kWarning),
            ],
          ),
          if (plannedEntries.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
            const SizedBox(height: 6),
            ...plannedEntries.map(
              (e) => _PlannedRow(
                entry: e,
                onConfirm: () => appState.confirmTemplateEntry(meal, e),
                onRemove: () => appState.removeEntry(meal, e),
              ),
            ),
          ],
          if (loggedEntries.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
            const SizedBox(height: 6),
            ...loggedEntries.map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${e.food.name} x${e.multiplier}',
                        style: const TextStyle(
                          color: kTextPrimary,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${e.totalCalories.round()} kcal',
                      style: const TextStyle(color: kTextMuted, fontSize: 12),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: kTextMuted,
                        size: 16,
                      ),
                      onPressed: () => appState.removeEntry(meal, e),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FoodSearchPage(meal: meal)),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: kAccent,
                side: const BorderSide(color: kAccent),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Add Food',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A template-sourced entry shown as "planned, tap to confirm" — tapping
/// the row acknowledges it (clears the fromTemplate tag) without changing
/// totals, since it already counted toward them.
class _PlannedRow extends StatelessWidget {
  final LoggedEntry entry;
  final VoidCallback onConfirm;
  final VoidCallback onRemove;

  const _PlannedRow({
    required this.entry,
    required this.onConfirm,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onConfirm,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.schedule_rounded, color: kWarning, size: 14),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${entry.food.name} x${entry.multiplier} · planned, tap to confirm',
                style: const TextStyle(
                  color: kTextSecondary,
                  fontSize: 12.5,
                  fontStyle: FontStyle.italic,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${entry.totalCalories.round()} kcal',
              style: const TextStyle(color: kTextMuted, fontSize: 12),
            ),
            IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: kTextMuted,
                size: 16,
              ),
              onPressed: onRemove,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
