// lib/screens/shopping_list_page.dart
//
// ShoppingListPage: auto-generated, deduped-and-summed list of every food
// needed across a MealPlanTemplate (the one currently being viewed on
// MealPlanDetailPage — passed in directly rather than read from an
// AppState.activePlan, which no longer exists). Checked-off state is local
// to this screen — the list itself is always re-derived from the
// template, never persisted, so it can't go stale.

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/colors.dart';

class ShoppingListPage extends StatefulWidget {
  final MealPlanTemplate template;

  const ShoppingListPage({super.key, required this.template});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final Set<String> _checked = <String>{};

  /// Sums identical foods (by name) across every day of the template into
  /// one shopping-list entry each, scaling macros by total quantity.
  List<FoodItem> _generateShoppingList() {
    final qtyByName = <String, double>{};
    final refByName = <String, FoodItem>{};
    for (final meals in widget.template.daysOfWeek.values) {
      for (final m in meals) {
        qtyByName[m.food.name] = (qtyByName[m.food.name] ?? 0) + m.multiplier;
        refByName[m.food.name] = m.food;
      }
    }

    final result = qtyByName.entries.map((e) {
      final base = refByName[e.key]!;
      final qty = e.value;
      final qtyLabel = qty % 1 == 0
          ? qty.toStringAsFixed(0)
          : qty.toStringAsFixed(1);
      return FoodItem(
        name: base.name,
        brandOrSource: base.brandOrSource,
        servingSize: '$qtyLabel × ${base.servingSize}',
        calories: base.calories * qty,
        protein: base.protein * qty,
        carbs: base.carbs * qty,
        fats: base.fats * qty,
        category: base.category,
        dietType: base.dietType,
      );
    }).toList();

    result.sort((a, b) => a.category.compareTo(b.category));
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final items = _generateShoppingList();
    final grouped = <String, List<FoodItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }
    final categories = grouped.keys.toList()..sort();

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: const Text(
          'Shopping List',
          style: TextStyle(
            color: kTextPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: items.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'This plan has no meals yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kTextSecondary),
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                itemCount: categories.length,
                itemBuilder: (context, i) {
                  final category = categories[i];
                  final categoryItems = grouped[category]!;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category,
                          style: const TextStyle(
                            color: kTextSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...categoryItems.map(
                          (item) => _ShoppingListTile(
                            item: item,
                            checked: _checked.contains(item.name),
                            onToggle: () => setState(() {
                              if (!_checked.remove(item.name)) {
                                _checked.add(item.name);
                              }
                            }),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _ShoppingListTile extends StatelessWidget {
  final FoodItem item;
  final bool checked;
  final VoidCallback onToggle;

  const _ShoppingListTile({
    required this.item,
    required this.checked,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onToggle,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                checked
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: checked ? kSuccess : kTextMuted,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.name,
                  style: TextStyle(
                    color: checked ? kTextMuted : kTextPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.5,
                    decoration: checked
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
              ),
              Text(
                item.servingSize,
                style: const TextStyle(color: kTextMuted, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
