// lib/screens/recipe_detail_page.dart
//
// RecipeDetailPage: full view of one saved recipe — ingredients, steps,
// per-serving macros — with Edit/Delete and a "Log this" action that adds
// one serving (via Recipe.asFoodItem()) to a chosen meal for today.

import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/recipe.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/common_widgets.dart';
import 'recipe_editor_page.dart';

class RecipeDetailPage extends StatelessWidget {
  final String recipeId;
  const RecipeDetailPage({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    // AnimatedBuilder so editing this recipe (via RecipeEditorPage) and
    // popping back here shows the updated name/ingredients/macros right
    // away, instead of the stale snapshot from when this page first built.
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final recipe = appState.myRecipes.where((r) => r.id == recipeId);
        if (recipe.isEmpty) {
          return const Scaffold(
            backgroundColor: kBgColor,
            body: Center(
              child: Text(
                'This recipe was deleted.',
                style: TextStyle(color: kTextSecondary),
              ),
            ),
          );
        }
        final r = recipe.first;
        return _buildScaffold(context, appState, r);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, AppState appState, Recipe r) {
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: Text(
          r.name,
          style: const TextStyle(
            color: kTextPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: kTextSecondary),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RecipeEditorPage(existing: r),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: kWarning),
            onPressed: () => _confirmDelete(context, appState, r),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Text(
                    'Per Serving',
                    style: TextStyle(
                      color: kTextSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      StatColumn(
                        label: 'Calories',
                        value: r.caloriesPerServing.round().toString(),
                        unit: 'kcal',
                        color: kTextPrimary,
                      ),
                      StatColumn(
                        label: 'Protein',
                        value: r.proteinPerServing.round().toString(),
                        unit: 'g',
                        color: kAccent,
                      ),
                      StatColumn(
                        label: 'Carbs',
                        value: r.carbsPerServing.round().toString(),
                        unit: 'g',
                        color: kSuccess,
                      ),
                      StatColumn(
                        label: 'Fat',
                        value: r.fatsPerServing.round().toString(),
                        unit: 'g',
                        color: kWarning,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Ingredients',
              style: TextStyle(
                color: kTextPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ...r.ingredients.map(
              (ing) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    const Icon(
                      Icons.circle,
                      size: 5,
                      color: kTextMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${ing.food.name} × ${ing.quantityMultiplier % 1 == 0 ? ing.quantityMultiplier.toStringAsFixed(0) : ing.quantityMultiplier.toStringAsFixed(1)}',
                        style: const TextStyle(
                          color: kTextPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Text(
                      '${ing.calories.round()} kcal',
                      style: const TextStyle(color: kTextMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            if (r.steps.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text(
                'Steps',
                style: TextStyle(
                  color: kTextPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ...r.steps.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${e.key + 1}.',
                        style: const TextStyle(
                          color: kAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.value,
                          style: const TextStyle(color: kTextPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: ElevatedButton.icon(
            onPressed: () => _pickMealAndLog(context, appState, r.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: kAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.restaurant_rounded),
            label: const Text(
              'Log This',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  void _pickMealAndLog(
    BuildContext context,
    AppState appState,
    String recipeId,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Log to which meal?',
                  style: TextStyle(
                    color: kTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                for (final meal in MealType.values)
                  ListTile(
                    leading: Icon(meal.icon, color: kAccent),
                    title: Text(
                      meal.label,
                      style: const TextStyle(color: kTextPrimary),
                    ),
                    onTap: () {
                      final recipe = appState.myRecipes.firstWhere(
                        (r) => r.id == recipeId,
                      );
                      appState.addFood(meal, recipe.asFoodItem());
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: kCardColorLight,
                          duration: const Duration(milliseconds: 900),
                          content: Text(
                            '${recipe.name} added to ${meal.label}',
                            style: const TextStyle(color: kTextPrimary),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, AppState appState, Recipe r) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text(
          'Delete this recipe?',
          style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '"${r.name}" will be permanently removed. This can\'t be undone.',
          style: const TextStyle(color: kTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: kTextSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              appState.deleteRecipe(r.id);
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: kWarning, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
