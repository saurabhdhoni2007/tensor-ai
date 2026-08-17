// lib/widgets/save_recipe_dialog.dart
//
// Shared "name this recipe" dialog used by both the per-meal "Save to
// Recipe" action on MealCard and the "Save Today as Recipe" button on
// DietDashboard. Prompts for a name, then calls the matching AppState
// builder (recipeFromMeal / recipeFromDay) and toasts a link to
// My Recipes.

import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/recipe.dart';
import '../screens/recipes_page.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';

/// Shows the naming dialog, then saves the recipe. Pass [meal] to save just
/// that meal's logged items for today; omit it to bundle the whole day.
Future<void> showSaveRecipeDialog(
  BuildContext context,
  AppState appState, {
  MealType? meal,
}) async {
  final controller = TextEditingController();

  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: kCardColor,
      title: Text(
        meal == null ? 'Save Today as Recipe' : 'Save ${meal.label} as Recipe',
        style: const TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold),
      ),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: const TextStyle(color: kTextPrimary),
        decoration: const InputDecoration(hintText: 'Recipe name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(controller.text.trim()),
          child: const Text('Save', style: TextStyle(color: kAccent)),
        ),
      ],
    ),
  );

  if (name == null || name.isEmpty) return;

  final Recipe recipe = meal == null
      ? appState.recipeFromDay(name: name)
      : appState.recipeFromMeal(meal, name: name);

  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kCardColorLight,
      content: Text(
        'Saved "${recipe.name}" to My Recipes',
        style: const TextStyle(color: kTextPrimary),
      ),
      action: SnackBarAction(
        label: 'View',
        textColor: kAccent,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const RecipesPage()),
          );
        },
      ),
    ),
  );
}
