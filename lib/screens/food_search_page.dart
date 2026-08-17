// lib/screens/food_search_page.dart
//
// Full-screen food search: search bar, category chips, and
// Recent / Popular / All Foods sections (or filtered results).

import 'package:flutter/material.dart';

import '../data/food_database.dart';
import '../models/enums.dart';
import '../models/food_item.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/food_tile.dart';
import 'add_custom_food_page.dart';

class FoodSearchPage extends StatefulWidget {
  final MealType meal;
  const FoodSearchPage({super.key, required this.meal});

  @override
  State<FoodSearchPage> createState() => _FoodSearchPageState();
}

class _FoodSearchPageState extends State<FoodSearchPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<FoodItem> _results(AppState appState) {
    Iterable<FoodItem> list = [...kFoodDatabase, ...appState.customFoods];
    if (_category != null) {
      list = list.where((f) => f.category == _category);
    }
    if (_query.trim().isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where(
        (f) =>
            f.name.toLowerCase().contains(q) ||
            f.brandOrSource.toLowerCase().contains(q),
      );
    }
    return list.toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final showSections = _query.trim().isEmpty && _category == null;

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: Text(
          'Add to ${widget.meal.label}',
          style: const TextStyle(
            color: kTextPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Add Custom Food',
            icon: const Icon(Icons.add_circle_outline_rounded, color: kTextSecondary),
            onPressed: () async {
              final created = await Navigator.of(context).push<FoodItem>(
                MaterialPageRoute(builder: (_) => const AddCustomFoodPage()),
              );
              if (created != null) _add(appState, created);
            },
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Done',
              style: TextStyle(color: kAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: kCardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(color: kTextPrimary),
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search foods (e.g. butter chicken)',
                    hintStyle: TextStyle(color: kTextMuted),
                    prefixIcon: Icon(Icons.search, color: kTextSecondary),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 4,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: kFoodCategories.map((c) {
                  final selected = _category == c;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _category = selected ? null : c),
                      backgroundColor: kCardColor,
                      selectedColor: kAccent,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : kTextSecondary,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide.none,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: showSections
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      children: [
                        if (appState.quickAddFoods.isNotEmpty) ...[
                          _sectionHeader('Quick Add'),
                          ...appState.quickAddFoods.map((f) => _tile(appState, f)),
                          const SizedBox(height: 12),
                        ],
                        if (appState.customFoods.isNotEmpty) ...[
                          _sectionHeader('My Custom Foods'),
                          ...appState.customFoods.map((f) => _tile(appState, f)),
                          const SizedBox(height: 12),
                        ],
                        if (appState.recentFoods.isNotEmpty) ...[
                          _sectionHeader('Recent Foods'),
                          ...appState.recentFoods.map((f) => _tile(appState, f)),
                          const SizedBox(height: 12),
                        ],
                        _sectionHeader('Popular Foods'),
                        ...appState.popularFoods.map((f) => _tile(appState, f)),
                        const SizedBox(height: 12),
                        _sectionHeader('All Foods'),
                        ...kFoodDatabase.map((f) => _tile(appState, f)),
                      ],
                    )
                  : _results(appState).isEmpty
                  ? const Center(
                      child: Text(
                        'No matching foods found.',
                        style: TextStyle(color: kTextSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: _results(appState).length,
                      itemBuilder: (context, i) => _tile(appState, _results(appState)[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(AppState appState, FoodItem food) => FoodTile(
        food: food,
        onAdd: () => _add(appState, food),
        isQuickAdd: appState.isQuickAdd(food),
        onToggleQuickAdd: () => appState.toggleQuickAdd(food),
      );

  Widget _sectionHeader(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: kTextSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  void _add(AppState appState, FoodItem food) {
    appState.addFood(widget.meal, food);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: kCardColorLight,
        duration: const Duration(milliseconds: 800),
        content: Text(
          '${food.name} added to ${widget.meal.label}',
          style: const TextStyle(color: kTextPrimary),
        ),
      ),
    );
  }
}
