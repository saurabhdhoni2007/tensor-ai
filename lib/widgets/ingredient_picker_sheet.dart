// lib/widgets/ingredient_picker_sheet.dart
//
// IngredientPickerSheet: a modal bottom sheet used by RecipeEditorPage to
// add an ingredient. Searches the seed food DB + the user's custom foods,
// then asks for a quantity multiplier (in servings of that FoodItem) before
// returning a RecipeIngredient via Navigator.pop.

import 'package:flutter/material.dart';

import '../data/food_database.dart';
import '../models/food_item.dart';
import '../models/recipe.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';

Future<RecipeIngredient?> showIngredientPickerSheet(BuildContext context) {
  return showModalBottomSheet<RecipeIngredient>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _IngredientPickerSheet(),
  );
}

class _IngredientPickerSheet extends StatefulWidget {
  const _IngredientPickerSheet();

  @override
  State<_IngredientPickerSheet> createState() =>
      _IngredientPickerSheetState();
}

class _IngredientPickerSheetState extends State<_IngredientPickerSheet> {
  String _query = '';
  FoodItem? _selected;
  double _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final all = [...kFoodDatabase, ...appState.customFoods];
    final results = _query.trim().isEmpty
        ? all
        : all.where(
            (f) => f.name.toLowerCase().contains(_query.toLowerCase()),
          );

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: kBgColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: _selected == null
              ? _searchView(results.toList(), scrollController)
              : _quantityView(),
        );
      },
    );
  }

  Widget _searchView(
    List<FoodItem> results,
    ScrollController scrollController,
  ) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: kTextMuted.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Add Ingredient',
          style: TextStyle(
            color: kTextPrimary,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: kCardColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: TextField(
            autofocus: true,
            style: const TextStyle(color: kTextPrimary),
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Search foods',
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
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            controller: scrollController,
            itemCount: results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final f = results[i];
              return Material(
                color: kCardColor,
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                  onTap: () => setState(() => _selected = f),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(
                    f.name,
                    style: const TextStyle(
                      color: kTextPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    '${f.servingSize} • ${f.calories.round()} kcal',
                    style: const TextStyle(color: kTextMuted, fontSize: 12),
                  ),
                  trailing: f.isCustom
                      ? const _CustomBadge()
                      : const Icon(
                          Icons.add_circle_outline_rounded,
                          color: kAccent,
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _quantityView() {
    final food = _selected!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: kTextPrimary),
              onPressed: () => setState(() => _selected = null),
            ),
            Expanded(
              child: Text(
                food.name,
                style: const TextStyle(
                  color: kTextPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'How many servings (${food.servingSize}) go into this recipe?',
            style: const TextStyle(color: kTextSecondary, fontSize: 13),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _stepperButton(
              Icons.remove_rounded,
              () => setState(() => _quantity = (_quantity - 0.5).clamp(0.5, 20)),
            ),
            SizedBox(
              width: 80,
              child: Text(
                _quantity % 1 == 0
                    ? _quantity.toStringAsFixed(0)
                    : _quantity.toStringAsFixed(1),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kTextPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _stepperButton(
              Icons.add_rounded,
              () => setState(() => _quantity = (_quantity + 0.5).clamp(0.5, 20)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).pop(
              RecipeIngredient(food: food, quantityMultiplier: _quantity),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: kAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Add to Recipe',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stepperButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: kCardColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: kTextPrimary, size: 20),
        ),
      ),
    );
  }
}

class _CustomBadge extends StatelessWidget {
  const _CustomBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: kSuccess.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Custom',
        style: TextStyle(
          color: kSuccess,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
