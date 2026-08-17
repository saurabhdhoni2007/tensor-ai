// lib/screens/meal_plan_detail_page.dart
//
// MealPlanDetailPage: read-only day-by-day view of a single
// MealPlanTemplate. There is no editable/active-plan mode anymore — the
// only action here is "Add to Today", which copies the selected day's
// PlannedMeals straight into the diary via
// AppState.applyTemplateDayToToday.

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/common_widgets.dart';
import 'shopping_list_page.dart';

class MealPlanDetailPage extends StatefulWidget {
  final MealPlanTemplate template;

  /// Optional: called after a successful "Add to Today" if the caller
  /// wants to offer navigating straight to the Diary tab (e.g. from the
  /// snackbar action). When null, no such action is shown.
  final VoidCallback? onNavigateToDiary;

  const MealPlanDetailPage.template(
    this.template, {
    super.key,
    this.onNavigateToDiary,
  });

  @override
  State<MealPlanDetailPage> createState() => _MealPlanDetailPageState();
}

class _MealPlanDetailPageState extends State<MealPlanDetailPage> {
  int _selectedDay = DateTime.now().weekday; // 1..7, defaults to today

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final daysOfWeek = widget.template.daysOfWeek;
    final meals = daysOfWeek[_selectedDay] ?? const <PlannedMeal>[];
    final dayCalories = meals.fold<double>(0, (s, m) => s + m.calories);

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: Text(
          widget.template.title,
          style: const TextStyle(
            color: kTextPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Shopping List',
            icon: const Icon(
              Icons.shopping_basket_rounded,
              color: kTextPrimary,
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ShoppingListPage(template: widget.template),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _DaySelector(
              selectedDay: _selectedDay,
              onSelect: (d) => setState(() => _selectedDay = d),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    kWeekdayShortLabels[_selectedDay - 1],
                    style: const TextStyle(
                      color: kTextPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${dayCalories.round()} kcal',
                    style: const TextStyle(
                      color: kTextSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: meals.isEmpty
                  ? const Center(
                      child: Text(
                        'No meals planned for this day.',
                        style: TextStyle(color: kTextSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      itemCount: meals.length,
                      itemBuilder: (context, index) {
                        return _PlannedMealTile(meal: meals[index]);
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: meals.isEmpty
                      ? null
                      : () => _addToToday(context, appState),
                  icon: const Icon(Icons.add_task_rounded),
                  label: Text(
                    'Add ${kWeekdayShortLabels[_selectedDay - 1]} to Today',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToToday(BuildContext context, AppState appState) {
    appState.applyTemplateDayToToday(widget.template, _selectedDay);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: kCardColorLight,
        content: const Text(
          'Added to today\'s diary',
          style: TextStyle(color: kTextPrimary),
        ),
        action: widget.onNavigateToDiary == null
            ? null
            : SnackBarAction(
                label: 'View Diary',
                textColor: kAccent,
                onPressed: widget.onNavigateToDiary!,
              ),
      ),
    );
  }
}

class _DaySelector extends StatelessWidget {
  final int selectedDay;
  final ValueChanged<int> onSelect;

  const _DaySelector({required this.selectedDay, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: 7,
        itemBuilder: (context, i) {
          final day = i + 1;
          final selected = day == selectedDay;
          return GestureDetector(
            onTap: () => onSelect(day),
            child: Container(
              width: 48,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? kAccent : kCardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? kAccent
                      : Colors.black.withValues(alpha: 0.05),
                ),
              ),
              child: Text(
                kWeekdayShortLabels[i],
                style: TextStyle(
                  color: selected ? Colors.white : kTextSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PlannedMealTile extends StatelessWidget {
  final PlannedMeal meal;

  const _PlannedMealTile({required this.meal});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: kAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(meal.mealType.icon, color: kAccent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.mealType.label,
                  style: const TextStyle(color: kTextMuted, fontSize: 11),
                ),
                Text(
                  meal.multiplier > 1
                      ? '${meal.food.name} × ${meal.multiplier}'
                      : meal.food.name,
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    MacroTag(
                      label: '${meal.calories.round()} kcal',
                      color: kTextSecondary,
                    ),
                    MacroTag(label: 'P ${meal.protein.round()}g', color: kAccent),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
