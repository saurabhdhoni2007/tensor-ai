// lib/widgets/food_tile.dart
//
// FoodTile: a single row in the food search list, with macro tags and an
// "Add" button.

import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../theme/colors.dart';
import 'common_widgets.dart';

class FoodTile extends StatelessWidget {
  final FoodItem food;
  final VoidCallback onAdd;
  final bool isQuickAdd;
  final VoidCallback? onToggleQuickAdd;
  const FoodTile({
    super.key,
    required this.food,
    required this.onAdd,
    this.isQuickAdd = false,
    this.onToggleQuickAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        food.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: kTextPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (food.isCustom) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: kFatColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Custom',
                          style: TextStyle(color: kFatColor, fontSize: 9.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${food.brandOrSource} • ${food.servingSize}',
                  style: const TextStyle(color: kTextMuted, fontSize: 12),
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
                    MacroTag(
                      label: 'C ${food.carbs.round()}g',
                      color: kSuccess,
                    ),
                    MacroTag(
                      label: 'F ${food.fats.round()}g',
                      color: kWarning,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onToggleQuickAdd != null)
            IconButton(
              onPressed: onToggleQuickAdd,
              tooltip: isQuickAdd ? 'Remove from Quick Add' : 'Pin to Quick Add',
              icon: Icon(
                isQuickAdd ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                color: isQuickAdd ? kWarning : kTextMuted,
                size: 20,
              ),
            ),
          const SizedBox(width: 4),
          ElevatedButton(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor: kAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Add',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
