// lib/widgets/recipe_card.dart
//
// RecipeCard: a tappable row in RecipesPage showing a recipe's name,
// ingredient count, and per-serving macros.

import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../theme/colors.dart';
import 'common_widgets.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const RecipeCard({super.key, required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: kFatColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.ramen_dining_rounded,
                  color: kFatColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      style: const TextStyle(
                        color: kTextPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${recipe.ingredients.length} ingredients • '
                      '${recipe.servings} servings',
                      style: const TextStyle(
                        color: kTextMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        MacroTag(
                          label: '${recipe.caloriesPerServing.round()} kcal',
                          color: kTextSecondary,
                        ),
                        MacroTag(
                          label: 'P ${recipe.proteinPerServing.round()}g',
                          color: kAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: kTextMuted,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
