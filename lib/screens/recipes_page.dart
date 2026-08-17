// lib/screens/recipes_page.dart
//
// RecipesPage: list of the user's saved recipes, reached from the Diet
// hub's "My Recipes" card. Empty state prompts creating the first one.

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_page.dart';
import 'recipe_editor_page.dart';

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: const Text(
          'My Recipes',
          style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Recipe',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RecipeEditorPage()),
        ),
      ),
      body: SafeArea(
        // Wrapped in AnimatedBuilder so creating/deleting a recipe on
        // RecipeEditorPage or RecipeDetailPage — then popping back here —
        // is reflected immediately, matching DietHubPage / MealPlanPage.
        child: AnimatedBuilder(
          animation: appState,
          builder: (context, _) {
            return appState.myRecipes.isEmpty
                ? _emptyState(context)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: appState.myRecipes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final recipe = appState.myRecipes[i];
                      return RecipeCard(
                        recipe: recipe,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                RecipeDetailPage(recipeId: recipe.id),
                          ),
                        ),
                      );
                    },
                  );
          },
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: kCardColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: kFatColor,
                size: 44,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No recipes yet',
              style: TextStyle(
                color: kTextPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Build a recipe from your food database and get '
              'automatic per-serving macros you can log in one tap.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextSecondary, fontSize: 13.5),
            ),
          ],
        ),
      ),
    );
  }
}
