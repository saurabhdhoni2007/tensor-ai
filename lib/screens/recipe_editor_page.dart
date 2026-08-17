// lib/screens/recipe_editor_page.dart
//
// RecipeEditorPage: create a new recipe or edit an existing one (pass
// [existing]). Ingredients come from IngredientPickerSheet; totals/macros
// are computed live via the Recipe model as ingredients change.

import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/common_widgets.dart';
import '../widgets/ingredient_picker_sheet.dart';

class RecipeEditorPage extends StatefulWidget {
  final Recipe? existing;
  const RecipeEditorPage({super.key, this.existing});

  @override
  State<RecipeEditorPage> createState() => _RecipeEditorPageState();
}

class _RecipeEditorPageState extends State<RecipeEditorPage> {
  late final TextEditingController _nameCtrl;
  late int _servings;
  late List<RecipeIngredient> _ingredients;
  late List<String> _steps;
  final TextEditingController _stepCtrl = TextEditingController();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _servings = e?.servings ?? 2;
    _ingredients = List.of(e?.ingredients ?? const <RecipeIngredient>[]);
    _steps = List.of(e?.steps ?? const <String>[]);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _stepCtrl.dispose();
    super.dispose();
  }

  double get _totalCalories =>
      _ingredients.fold(0.0, (s, i) => s + i.calories);
  double get _totalProtein => _ingredients.fold(0.0, (s, i) => s + i.protein);
  double get _totalCarbs => _ingredients.fold(0.0, (s, i) => s + i.carbs);
  double get _totalFats => _ingredients.fold(0.0, (s, i) => s + i.fats);

  Future<void> _addIngredient() async {
    final ingredient = await showIngredientPickerSheet(context);
    if (ingredient != null) {
      setState(() => _ingredients.add(ingredient));
    }
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty || _ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a name and at least one ingredient.'),
        ),
      );
      return;
    }

    final appState = AppStateProvider.of(context);
    final recipe = Recipe(
      id: widget.existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      steps: _steps,
      ingredients: _ingredients,
      servings: _servings,
    );

    if (_isEditing) {
      appState.updateRecipe(recipe);
    } else {
      appState.addRecipe(recipe);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: Text(
          _isEditing ? 'Edit Recipe' : 'New Recipe',
          style: const TextStyle(
            color: kTextPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(color: kAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            _label('Recipe Name'),
            _textField(_nameCtrl, hint: 'e.g. Homemade Lassi'),
            const SizedBox(height: 18),
            _label('Servings'),
            Row(
              children: [
                _stepper(
                  Icons.remove_rounded,
                  () => setState(() => _servings = (_servings - 1).clamp(1, 50)),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    '$_servings',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: kTextPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _stepper(
                  Icons.add_rounded,
                  () => setState(() => _servings = (_servings + 1).clamp(1, 50)),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _label('Ingredients'),
                TextButton.icon(
                  onPressed: _addIngredient,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add'),
                  style: TextButton.styleFrom(foregroundColor: kAccent),
                ),
              ],
            ),
            if (_ingredients.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kCardColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text(
                    'No ingredients yet — tap Add to search your food database.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kTextMuted, fontSize: 13),
                  ),
                ),
              )
            else
              ..._ingredients.asMap().entries.map((entry) {
                final i = entry.key;
                final ing = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: kCardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${ing.food.name}  ×${ing.quantityMultiplier % 1 == 0 ? ing.quantityMultiplier.toStringAsFixed(0) : ing.quantityMultiplier.toStringAsFixed(1)}',
                          style: const TextStyle(
                            color: kTextPrimary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Text(
                        '${ing.calories.round()} kcal',
                        style: const TextStyle(
                          color: kTextMuted,
                          fontSize: 12,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: kTextMuted,
                          size: 18,
                        ),
                        onPressed: () =>
                            setState(() => _ingredients.removeAt(i)),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 10),
            if (_ingredients.isNotEmpty) _macroSummary(),
            const SizedBox(height: 22),
            _label('Steps (optional)'),
            Row(
              children: [
                Expanded(
                  child: _textField(_stepCtrl, hint: 'Add a step'),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: kAccent),
                  icon: const Icon(Icons.add_rounded, color: Colors.white),
                  onPressed: () {
                    final text = _stepCtrl.text.trim();
                    if (text.isEmpty) return;
                    setState(() {
                      _steps.add(text);
                      _stepCtrl.clear();
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._steps.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text(
                      '${entry.key + 1}. ',
                      style: const TextStyle(
                        color: kAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(color: kTextPrimary),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: kTextMuted,
                        size: 16,
                      ),
                      onPressed: () =>
                          setState(() => _steps.removeAt(entry.key)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _macroSummary() {
    final perServingCal = _servings <= 0 ? 0.0 : _totalCalories / _servings;
    final perServingP = _servings <= 0 ? 0.0 : _totalProtein / _servings;
    final perServingC = _servings <= 0 ? 0.0 : _totalCarbs / _servings;
    final perServingF = _servings <= 0 ? 0.0 : _totalFats / _servings;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kAccent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Text(
            'Per Serving',
            style: TextStyle(
              color: kTextSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              StatColumn(
                label: 'Calories',
                value: perServingCal.round().toString(),
                unit: 'kcal',
                color: kTextPrimary,
              ),
              StatColumn(
                label: 'Protein',
                value: perServingP.round().toString(),
                unit: 'g',
                color: kAccent,
              ),
              StatColumn(
                label: 'Carbs',
                value: perServingC.round().toString(),
                unit: 'g',
                color: kSuccess,
              ),
              StatColumn(
                label: 'Fat',
                value: perServingF.round().toString(),
                unit: 'g',
                color: kWarning,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: kTextPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _textField(TextEditingController ctrl, {required String hint}) {
    return Container(
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(color: kTextPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: kTextMuted),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _stepper(IconData icon, VoidCallback onTap) {
    return Material(
      color: kCardColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: kTextPrimary, size: 18),
        ),
      ),
    );
  }
}
