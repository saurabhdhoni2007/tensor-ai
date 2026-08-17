// lib/data/meal_plan_templates.dart
//
// Seed data: pre-built MealPlanTemplates a user can browse and adopt from
// the Meal Plan screen. Built entirely from foods already in
// food_database.dart (via `_food`) so nutrition numbers stay single-source
// of truth — no duplicated macro values here.
//
// Each template rotates 3 day-patterns (A/B/C) across the 7 weekdays for
// variety without hand-writing 7 fully distinct days per template.

import '../models/enums.dart';
import '../models/food_item.dart';
import '../models/meal_plan.dart';
import 'food_database.dart';

/// Looks up a FoodItem by exact name. Throws (loudly, at startup) if the
/// name doesn't exist in kFoodDatabase — deliberately strict so a typo in
/// this seed file fails fast instead of silently dropping a meal.
FoodItem _food(String name) {
  return kFoodDatabase.firstWhere(
    (f) => f.name == name,
    orElse: () => throw StateError(
      'meal_plan_templates.dart: "$name" not found in kFoodDatabase',
    ),
  );
}

PlannedMeal _meal(MealType type, String name, {int multiplier = 1}) {
  return PlannedMeal(mealType: type, food: _food(name), multiplier: multiplier);
}

/// Rotates three day-patterns across a 7-day week: A B C A B C A.
Map<int, List<PlannedMeal>> _rotateWeek(
  List<PlannedMeal> patternA,
  List<PlannedMeal> patternB,
  List<PlannedMeal> patternC,
) {
  final patterns = [patternA, patternB, patternC];
  return {for (var day = 1; day <= 7; day++) day: patterns[(day - 1) % 3]};
}

final List<MealPlanTemplate> kMealPlanTemplates = <MealPlanTemplate>[
  // ---------------- HIGH PROTEIN VEG — FAT LOSS ----------------
  MealPlanTemplate(
    id: 'veg_fat_loss_high_protein',
    title: 'High Protein Veg',
    description:
        'A vegetarian fat-loss plan built around dals, paneer and sprouts '
        'to keep protein up while calories stay in a deficit.',
    goalTag: Goal.fatLoss,
    dietType: DietType.veg,
    daysOfWeek: _rotateWeek(
      [
        _meal(MealType.breakfast, 'Greek Yogurt (Plain)'),
        _meal(MealType.breakfast, 'Oats (Dry)'),
        _meal(MealType.lunch, 'Dal Tadka'),
        _meal(MealType.lunch, 'Plain Rice (Cooked)'),
        _meal(MealType.snacks, 'Roasted Peanuts'),
        _meal(MealType.dinner, 'Chana Masala'),
        _meal(MealType.dinner, 'Roti (Whole Wheat)'),
      ],
      [
        _meal(MealType.breakfast, 'Sprouts Salad'),
        _meal(MealType.breakfast, 'Multigrain Bread (2 slices)'),
        _meal(MealType.lunch, 'Rajma Chawal'),
        _meal(MealType.snacks, 'Whey Protein (1 scoop)'),
        _meal(MealType.dinner, 'Palak Paneer'),
        _meal(MealType.dinner, 'Roti (Whole Wheat)'),
      ],
      [
        _meal(MealType.breakfast, 'Moong Dal Cheela'),
        _meal(MealType.breakfast, 'Curd (Dahi, Homemade)'),
        _meal(MealType.lunch, 'Quinoa (Cooked)'),
        _meal(MealType.lunch, 'Boiled Chickpeas'),
        _meal(MealType.lunch, 'Mixed Vegetable Salad'),
        _meal(MealType.snacks, 'Buttermilk (Chaas)'),
        _meal(MealType.dinner, 'Cauliflower Sabzi'),
        _meal(MealType.dinner, 'Roti (Whole Wheat)'),
      ],
    ),
  ),

  // ---------------- HIGH PROTEIN NON-VEG — MUSCLE GAIN ----------------
  MealPlanTemplate(
    id: 'nonveg_muscle_gain_high_protein',
    title: 'High Protein Non-Veg',
    description:
        'Chicken, fish and eggs across the day for a calorie surplus '
        'geared toward muscle gain.',
    goalTag: Goal.muscleGain,
    dietType: DietType.nonVeg,
    daysOfWeek: _rotateWeek(
      [
        _meal(MealType.breakfast, 'Egg, Boiled (1 large)', multiplier: 2),
        _meal(MealType.breakfast, 'Oats (Dry)'),
        _meal(MealType.lunch, 'Grilled Chicken Breast'),
        _meal(MealType.lunch, 'Brown Rice (Cooked)'),
        _meal(MealType.snacks, 'Whey Protein (1 scoop)'),
        _meal(MealType.snacks, 'Peanut Butter (2 tbsp)'),
        _meal(MealType.dinner, 'Chicken Curry'),
        _meal(MealType.dinner, 'Roti (Whole Wheat)'),
      ],
      [
        _meal(MealType.breakfast, 'Egg Whites', multiplier: 2),
        _meal(MealType.breakfast, 'Multigrain Bread (2 slices)'),
        _meal(MealType.lunch, 'Chicken Biryani'),
        _meal(MealType.snacks, 'Greek Yogurt (Plain)'),
        _meal(MealType.snacks, 'Almonds (10 pcs)'),
        _meal(MealType.dinner, 'Fish Curry'),
        _meal(MealType.dinner, 'Plain Rice (Cooked)'),
      ],
      [
        _meal(MealType.breakfast, 'Protein Shake (Milk + Whey)'),
        _meal(MealType.breakfast, 'Banana (Medium)'),
        _meal(MealType.lunch, 'Butter Chicken'),
        _meal(MealType.lunch, 'Naan'),
        _meal(MealType.snacks, 'Boiled Chickpeas'),
        _meal(MealType.dinner, 'Grilled Chicken Breast'),
        _meal(MealType.dinner, 'Sweet Potato (Boiled)'),
        _meal(MealType.dinner, 'Broccoli (Steamed)'),
      ],
    ),
  ),

  // ---------------- BALANCED EGGETARIAN — MAINTENANCE ----------------
  MealPlanTemplate(
    id: 'egg_maintenance_balanced',
    title: 'Balanced Eggetarian',
    description:
        'A well-rounded maintenance plan mixing eggs, dals and vegetables '
        'for steady, sustainable eating.',
    goalTag: Goal.maintenance,
    dietType: DietType.egg,
    daysOfWeek: _rotateWeek(
      [
        _meal(MealType.breakfast, 'Egg, Boiled (1 large)'),
        _meal(MealType.breakfast, 'Multigrain Bread (2 slices)'),
        _meal(MealType.lunch, 'Dal Tadka'),
        _meal(MealType.lunch, 'Plain Rice (Cooked)'),
        _meal(MealType.lunch, 'Mixed Vegetable Salad'),
        _meal(MealType.snacks, 'Apple (Medium)'),
        _meal(MealType.dinner, 'Palak Paneer'),
        _meal(MealType.dinner, 'Roti (Whole Wheat)'),
      ],
      [
        _meal(MealType.breakfast, 'French Toast (2 slices)'),
        _meal(MealType.breakfast, 'Orange Juice (Fresh)'),
        _meal(MealType.lunch, 'Rajma Chawal'),
        _meal(MealType.snacks, 'Trail Mix'),
        _meal(MealType.dinner, 'Chana Masala'),
        _meal(MealType.dinner, 'Roti (Whole Wheat)'),
      ],
      [
        _meal(MealType.breakfast, 'Poha'),
        _meal(MealType.breakfast, 'Black Coffee'),
        _meal(MealType.lunch, 'Egg Whites', multiplier: 2),
        _meal(MealType.lunch, 'Brown Rice (Cooked)'),
        _meal(MealType.lunch, 'Broccoli (Steamed)'),
        _meal(MealType.snacks, 'Greek Yogurt (Plain)'),
        _meal(MealType.dinner, 'Veg Biryani'),
        _meal(MealType.dinner, 'Curd (Dahi, Homemade)'),
      ],
    ),
  ),

  // ---------------- JAIN — FAT LOSS ----------------
  MealPlanTemplate(
    id: 'jain_fat_loss',
    title: 'Jain Fat Loss',
    description:
        'Built only from Jain-safe items — no onion, garlic or root '
        'vegetables — for a fat-loss calorie target.',
    goalTag: Goal.fatLoss,
    dietType: DietType.veg,
    daysOfWeek: _rotateWeek(
      [
        _meal(MealType.breakfast, 'Greek Yogurt (Plain)'),
        _meal(MealType.breakfast, 'Oats (Dry)'),
        _meal(MealType.lunch, 'Plain Rice (Cooked)'),
        _meal(MealType.lunch, 'Curd (Dahi, Homemade)'),
        _meal(MealType.lunch, 'Mixed Vegetable Salad'),
        _meal(MealType.snacks, 'Roasted Peanuts'),
        _meal(MealType.dinner, 'Roti (Whole Wheat)'),
        _meal(MealType.dinner, 'Spinach (Cooked)'),
      ],
      [
        _meal(MealType.breakfast, 'Upma'),
        _meal(MealType.breakfast, 'Black Coffee'),
        _meal(MealType.lunch, 'Quinoa (Cooked)'),
        _meal(MealType.lunch, 'Boiled Chickpeas'),
        _meal(MealType.lunch, 'Broccoli (Steamed)'),
        _meal(MealType.snacks, 'Buttermilk (Chaas)'),
        _meal(MealType.dinner, 'Naan'),
        _meal(MealType.dinner, 'Paneer (Raw)'),
        _meal(MealType.dinner, 'Bell Pepper'),
      ],
      [
        _meal(MealType.breakfast, 'Sattu (Roasted Gram Flour)'),
        _meal(MealType.breakfast, 'Banana (Medium)'),
        _meal(MealType.lunch, 'Plain Dosa'),
        _meal(MealType.lunch, 'Curd (Dahi, Homemade)'),
        _meal(MealType.snacks, 'Trail Mix'),
        _meal(MealType.dinner, 'Roti (Whole Wheat)'),
        _meal(MealType.dinner, 'Low Fat Cottage Cheese'),
        _meal(MealType.dinner, 'Tomato'),
      ],
    ),
  ),
];
