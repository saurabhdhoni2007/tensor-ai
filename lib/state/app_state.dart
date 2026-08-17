// lib/state/app_state.dart
//
// AppState: the single source of truth for the user's profile and logged
// food entries. Exposed to the widget tree via AppStateProvider, a thin
// InheritedNotifier wrapper.
//
// IMPORTANT: AppStateProvider must wrap the app's root widget (done in
// main.dart) or AppStateProvider.of(context) will fail to find it.

import 'package:flutter/material.dart';

import '../data/food_database.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  UserProfile? profile;

  // ---------------------------------------------------------------------
  // Part 5a — date-aware logging.
  //
  // Logs are now keyed by calendar day instead of being one flat map.
  // `mealLogs` is kept as a getter (not a field) so every existing call
  // site — MealCard, NutritionOverviewCard, addFood, mealTotals, etc. —
  // keeps working unchanged: it always resolves to whichever day is
  // currently selected.
  // ---------------------------------------------------------------------

  final Map<DateTime, Map<MealType, List<LoggedEntry>>> logsByDate = {};
  DateTime selectedDate = _dateKey(DateTime.now());

  static DateTime _dateKey(DateTime d) => DateTime(d.year, d.month, d.day);

  Map<MealType, List<LoggedEntry>> get mealLogs => logsByDate.putIfAbsent(
    _dateKey(selectedDate),
    () => {for (final m in MealType.values) m: <LoggedEntry>[]},
  );

  /// Switches the diary to a different day. Call before reading/mutating
  /// mealLogs to view or edit that day's entries.
  void selectDate(DateTime day) {
    selectedDate = _dateKey(day);
    notifyListeners();
  }

  bool isLoggedOn(DateTime day) {
    final entries = logsByDate[_dateKey(day)];
    if (entries == null) return false;
    return entries.values.any((list) => list.isNotEmpty);
  }

  /// Consecutive days (counting back from today) that have at least one
  /// logged entry. Breaks at the first gap.
  int get currentStreak {
    var count = 0;
    var day = _dateKey(DateTime.now());
    while (isLoggedOn(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  // ---------------------------------------------------------------------
  // Part 4 — My Recipes.
  // ---------------------------------------------------------------------

  final List<Recipe> myRecipes = <Recipe>[];

  void addRecipe(Recipe r) {
    myRecipes.add(r);
    notifyListeners();
  }

  void updateRecipe(Recipe r) {
    final idx = myRecipes.indexWhere((existing) => existing.id == r.id);
    if (idx >= 0) myRecipes[idx] = r;
    notifyListeners();
  }

  void deleteRecipe(String id) {
    myRecipes.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Part 5c — custom foods.
  // ---------------------------------------------------------------------

  final List<FoodItem> customFoods = <FoodItem>[];

  void addCustomFood(FoodItem food) {
    customFoods.add(food);
    notifyListeners();
  }

  void deleteCustomFood(String name) {
    customFoods.removeWhere((f) => f.name == name);
    notifyListeners();
  }

  /// User-pinned favorites, separate from the auto-tracked recentFoods —
  /// surfaced as a "Quick Add" row on the food search screen.
  final List<String> quickAddFoodNames = <String>[];

  void toggleQuickAdd(FoodItem food) {
    if (quickAddFoodNames.contains(food.name)) {
      quickAddFoodNames.remove(food.name);
    } else {
      quickAddFoodNames.insert(0, food.name);
    }
    notifyListeners();
  }

  bool isQuickAdd(FoodItem food) => quickAddFoodNames.contains(food.name);

  List<FoodItem> get quickAddFoods {
    final all = [...kFoodDatabase, ...customFoods];
    return quickAddFoodNames
        .map((n) => all.where((f) => f.name == n))
        .where((m) => m.isNotEmpty)
        .map((m) => m.first)
        .toList(growable: false);
  }

  // ---------------------------------------------------------------------
  // Part 5d — premium gating.
  // ---------------------------------------------------------------------

  bool isPremium = false;

  void setPremium(bool value) {
    isPremium = value;
    notifyListeners();
  }

  final List<String> _recentFoodNames = <String>[];

  /// Copies one day's PlannedMeals from a template straight into today's
  /// diary as LoggedEntry rows (tagged fromTemplate so MealCard can show
  /// them as "planned, tap to confirm"). This is the only plan-adoption
  /// flow now — there's no separate editable weekly plan anymore.
  void applyTemplateDayToToday(MealPlanTemplate template, int day) {
    final meals = template.daysOfWeek[day] ?? const <PlannedMeal>[];
    final todayKey = _dateKey(DateTime.now());
    final logs = logsByDate.putIfAbsent(
      todayKey,
      () => {for (final m in MealType.values) m: <LoggedEntry>[]},
    );
    for (final planned in meals) {
      logs[planned.mealType]!.add(
        LoggedEntry(
          food: planned.food,
          mealType: planned.mealType,
          multiplier: planned.multiplier,
          fromTemplate: true,
        ),
      );
    }
    notifyListeners();
  }

  /// Flips a template-sourced entry to a normal manually-acknowledged one.
  /// Doesn't change totals (it already counted) — just clears the
  /// "planned, tap to confirm" styling in MealCard.
  void confirmTemplateEntry(MealType meal, LoggedEntry entry) {
    entry.fromTemplate = false;
    notifyListeners();
  }

  /// Copies yesterday's full set of logged entries (every meal type) into
  /// today. Returns false (with no changes) if yesterday has no entries.
  bool repeatYesterday() {
    final todayKey = _dateKey(DateTime.now());
    final yesterdayKey = todayKey.subtract(const Duration(days: 1));
    final yesterday = logsByDate[yesterdayKey];
    if (yesterday == null || yesterday.values.every((l) => l.isEmpty)) {
      return false;
    }

    final logs = logsByDate.putIfAbsent(
      todayKey,
      () => {for (final m in MealType.values) m: <LoggedEntry>[]},
    );
    for (final entry in yesterday.entries) {
      for (final e in entry.value) {
        logs[entry.key]!.add(
          LoggedEntry(
            food: e.food,
            mealType: e.mealType,
            multiplier: e.multiplier,
          ),
        );
      }
    }
    notifyListeners();
    return true;
  }

  /// Builds a Recipe from today's logged entries for one meal type
  /// (ingredients at quantityMultiplier == each entry's multiplier), saves
  /// it via addRecipe, and returns it.
  Recipe recipeFromMeal(MealType meal, {String? name}) {
    final entries = mealLogs[meal] ?? const <LoggedEntry>[];
    final recipe = Recipe(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name ?? '${meal.label} — ${_dateKey(DateTime.now())}',
      steps: const <String>[],
      ingredients: entries
          .map(
            (e) => RecipeIngredient(
              food: e.food,
              quantityMultiplier: e.multiplier.toDouble(),
            ),
          )
          .toList(),
      servings: 1,
    );
    addRecipe(recipe);
    return recipe;
  }

  /// Builds a Recipe bundling every meal type logged today into one.
  Recipe recipeFromDay({String? name}) {
    final entries = allEntries();
    final recipe = Recipe(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name ?? 'Today — ${_dateKey(DateTime.now())}',
      steps: const <String>[],
      ingredients: entries
          .map(
            (e) => RecipeIngredient(
              food: e.food,
              quantityMultiplier: e.multiplier.toDouble(),
            ),
          )
          .toList(),
      servings: 1,
    );
    addRecipe(recipe);
    return recipe;
  }

  /// Candidates for swapping [original] within a plan: same or looser diet
  /// requirement (so a plan built around veg items never silently swaps in
  /// a non-veg one) and within ±20% of the original's calories.
  List<FoodItem> swapCandidates(FoodItem original) {
    final lowCal = original.calories * 0.8;
    final highCal = original.calories * 1.2;
    return kFoodDatabase
        .where(
          (f) =>
              f.name != original.name &&
              original.dietType.canEat(f.dietType) &&
              f.calories >= lowCal &&
              f.calories <= highCal,
        )
        .toList();
  }

  void setProfile(UserProfile p) {
    profile = p;
    notifyListeners();
  }

  void resetProfile() {
    profile = null;
    notifyListeners();
  }

  void addFood(MealType meal, FoodItem food) {
    final list = mealLogs[meal]!;
    final idx = list.indexWhere((e) => e.food.name == food.name);
    if (idx >= 0) {
      list[idx].multiplier += 1;
    } else {
      list.add(LoggedEntry(food: food, mealType: meal));
    }
    _recentFoodNames.remove(food.name);
    _recentFoodNames.insert(0, food.name);
    if (_recentFoodNames.length > 10) {
      _recentFoodNames.removeLast();
    }
    notifyListeners();
  }

  void incrementEntry(LoggedEntry entry) {
    entry.multiplier += 1;
    notifyListeners();
  }

  void decrementEntry(MealType meal, LoggedEntry entry) {
    entry.multiplier -= 1;
    if (entry.multiplier <= 0) {
      mealLogs[meal]!.remove(entry);
    }
    notifyListeners();
  }

  void removeEntry(MealType meal, LoggedEntry entry) {
    mealLogs[meal]!.remove(entry);
    notifyListeners();
  }

  List<LoggedEntry> allEntries() =>
      mealLogs.values.expand((e) => e).toList(growable: false);

  double get totalCalories =>
      allEntries().fold(0.0, (s, e) => s + e.totalCalories);
  double get totalProtein =>
      allEntries().fold(0.0, (s, e) => s + e.totalProtein);
  double get totalCarbs => allEntries().fold(0.0, (s, e) => s + e.totalCarbs);
  double get totalFats => allEntries().fold(0.0, (s, e) => s + e.totalFats);

  MealTotals mealTotals(MealType meal) {
    final list = mealLogs[meal]!;
    return MealTotals(
      calories: list.fold(0.0, (s, e) => s + e.totalCalories),
      protein: list.fold(0.0, (s, e) => s + e.totalProtein),
      carbs: list.fold(0.0, (s, e) => s + e.totalCarbs),
      fats: list.fold(0.0, (s, e) => s + e.totalFats),
    );
  }

  List<FoodItem> get recentFoods {
    final all = [...kFoodDatabase, ...customFoods];
    final result = <FoodItem>[];
    for (final name in _recentFoodNames) {
      final match = all.where((f) => f.name == name);
      if (match.isNotEmpty) result.add(match.first);
    }
    return result;
  }

  List<FoodItem> get popularFoods =>
      kFoodDatabase.where((f) => f.popular).toList(growable: false);

  // ---------------------------------------------------------------------
  // Part 5d — day-level micronutrient totals, feeding FullNutritionPanel.
  // Only items with data for a given nutrient contribute; nulls are
  // treated as 0 rather than excluding the whole day.
  // ---------------------------------------------------------------------

  double _sumMicro(double? Function(FoodItem) pick) => allEntries().fold(
    0.0,
    (s, e) => s + ((pick(e.food) ?? 0) * e.multiplier),
  );

  bool get hasAnyMicronutrientData =>
      allEntries().any((e) => e.food.hasMicronutrientData);

  double get totalFiberG => _sumMicro((f) => f.fiberG);
  double get totalSugarG => _sumMicro((f) => f.sugarG);
  double get totalSodiumMg => _sumMicro((f) => f.sodiumMg);
  double get totalIronMg => _sumMicro((f) => f.ironMg);
  double get totalCalciumMg => _sumMicro((f) => f.calciumMg);
  double get totalVitaminCMg => _sumMicro((f) => f.vitaminCMg);
  double get totalVitaminDMcg => _sumMicro((f) => f.vitaminDMcg);
  double get totalVitaminB12Mcg => _sumMicro((f) => f.vitaminB12Mcg);
}

/// Wrap the app (or any subtree) with this to make [AppState] available via
/// `AppStateProvider.of(context)`.
class AppStateProvider extends StatefulWidget {
  final Widget child;
  const AppStateProvider({super.key, required this.child});

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_AppStateScope>();
    assert(scope != null, 'AppStateProvider not found in widget tree');
    return scope!.notifier!;
  }

  @override
  State<AppStateProvider> createState() => _AppStateProviderState();
}

class _AppStateProviderState extends State<AppStateProvider> {
  final AppState _state = AppState();

  @override
  Widget build(BuildContext context) {
    return _AppStateScope(notifier: _state, child: widget.child);
  }
}

class _AppStateScope extends InheritedNotifier<AppState> {
  const _AppStateScope({
    required AppState super.notifier,
    required super.child,
  });
}
