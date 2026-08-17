// lib/widgets/meal_plan_card.dart
//
// MealPlanCard: browse-view card for one MealPlanTemplate. Shows title,
// goal + diet-type tags, avg daily calories, and an "Use this Plan" CTA.

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/colors.dart';
import 'common_widgets.dart';

class MealPlanCard extends StatelessWidget {
  final MealPlanTemplate template;
  final VoidCallback onTap;
  final VoidCallback onUsePlan;

  const MealPlanCard({
    super.key,
    required this.template,
    required this.onTap,
    required this.onUsePlan,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      template.title,
                      style: const TextStyle(
                        color: kTextPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${template.avgDailyCalories.round()} kcal/day',
                    style: const TextStyle(
                      color: kTextSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                template.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: kTextSecondary,
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  MacroTag(label: template.goalTag.label, color: kAccent),
                  const SizedBox(width: 6),
                  MacroTag(
                    label: template.dietType.label,
                    color: _dietTypeColor(template.dietType),
                  ),
                  const Spacer(),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      backgroundColor: kAccent.withValues(alpha: 0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: onUsePlan,
                    child: const Text(
                      'Use this Plan',
                      style: TextStyle(
                        color: kAccent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _dietTypeColor(DietType type) {
    switch (type) {
      case DietType.veg:
        return kSuccess;
      case DietType.egg:
        return kWarning;
      case DietType.nonVeg:
        return const Color(0xFFE0524A);
    }
  }
}
