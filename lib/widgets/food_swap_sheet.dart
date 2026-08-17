// lib/widgets/food_swap_sheet.dart
//
// FoodSwapSheet: bottom sheet shown when the user taps "Swap" on a planned
// meal. Lists alternatives from AppState.swapCandidates (same-or-looser
// diet requirement, calories within ±20%) and swaps on tap.

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import 'common_widgets.dart';

/// Shows the swap sheet. Returns the FoodItem the user picked, or null if
/// they dismissed without choosing.
Future<FoodItem?> showFoodSwapSheet(
  BuildContext context, {
  required FoodItem original,
}) {
  final appState = AppStateProvider.of(context);
  final candidates = appState.swapCandidates(original);

  return showModalBottomSheet<FoodItem>(
    context: context,
    backgroundColor: kBgColor,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: kTextMuted.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Swap "${original.name}"',
                        style: const TextStyle(
                          color: kTextPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: kTextMuted),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Similar calories, same diet type',
                    style: TextStyle(
                      color: kTextSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: candidates.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No close alternatives found for this item yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: kTextSecondary),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: candidates.length,
                        itemBuilder: (context, index) {
                          final food = candidates[index];
                          return _SwapCandidateTile(
                            food: food,
                            onTap: () => Navigator.of(sheetContext).pop(food),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      );
    },
  );
}

class _SwapCandidateTile extends StatelessWidget {
  final FoodItem food;
  final VoidCallback onTap;

  const _SwapCandidateTile({required this.food, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: const TextStyle(
                        color: kTextPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        MacroTag(
                          label: '${food.calories.round()} kcal',
                          color: kTextSecondary,
                        ),
                        MacroTag(
                          label: 'P ${food.protein.round()}g',
                          color: kAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.swap_horiz_rounded,
                color: kAccent,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
