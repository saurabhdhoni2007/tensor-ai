// lib/screens/add_custom_food_page.dart
//
// AddCustomFoodPage: lets a user create their own food item (e.g. "Lassi")
// via a per-100g/100ml calculator rather than typing one baked-in serving's
// macros by hand. The user enters macros per 100g (or 100ml), then picks
// how big their actual serving is (in grams/ml) and the screen scales the
// macros live. Optional micronutrients can be filled in too, feeding
// FullNutritionPanel. Saved items are tagged isCustom and merged into
// search results elsewhere (food_search_page.dart).

import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';

class AddCustomFoodPage extends StatefulWidget {
  const AddCustomFoodPage({super.key});

  @override
  State<AddCustomFoodPage> createState() => _AddCustomFoodPageState();
}

class _AddCustomFoodPageState extends State<AddCustomFoodPage> {
  final _nameCtrl = TextEditingController();
  final _per100CalCtrl = TextEditingController();
  final _per100ProteinCtrl = TextEditingController();
  final _per100CarbsCtrl = TextEditingController();
  final _per100FatsCtrl = TextEditingController();
  final _servingGramsCtrl = TextEditingController(text: '100');

  bool _isMl = false;
  bool _showMicros = false;
  String? _error;

  final _fiberCtrl = TextEditingController();
  final _sugarCtrl = TextEditingController();
  final _sodiumCtrl = TextEditingController();
  final _ironCtrl = TextEditingController();
  final _calciumCtrl = TextEditingController();
  final _vitCCtrl = TextEditingController();
  final _vitDCtrl = TextEditingController();
  final _vitB12Ctrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _per100CalCtrl.dispose();
    _per100ProteinCtrl.dispose();
    _per100CarbsCtrl.dispose();
    _per100FatsCtrl.dispose();
    _servingGramsCtrl.dispose();
    _fiberCtrl.dispose();
    _sugarCtrl.dispose();
    _sodiumCtrl.dispose();
    _ironCtrl.dispose();
    _calciumCtrl.dispose();
    _vitCCtrl.dispose();
    _vitDCtrl.dispose();
    _vitB12Ctrl.dispose();
    super.dispose();
  }

  double get _servingGrams => double.tryParse(_servingGramsCtrl.text.trim()) ?? 0;
  double get _scale => _servingGrams / 100.0;

  double _scaled(TextEditingController ctrl) =>
      (double.tryParse(ctrl.text.trim()) ?? 0) * _scale;

  void _save() {
    final name = _nameCtrl.text.trim();
    final per100Cal = double.tryParse(_per100CalCtrl.text.trim());
    final per100Protein = double.tryParse(_per100ProteinCtrl.text.trim());
    final per100Carbs = double.tryParse(_per100CarbsCtrl.text.trim());
    final per100Fats = double.tryParse(_per100FatsCtrl.text.trim());

    if (name.isEmpty) {
      setState(() => _error = 'Please give this food a name.');
      return;
    }
    if (per100Cal == null || per100Cal < 0) {
      setState(() => _error = 'Please enter calories per 100${_isMl ? 'ml' : 'g'}.');
      return;
    }
    if (_servingGrams <= 0) {
      setState(() => _error = 'Please enter a valid serving size.');
      return;
    }
    setState(() => _error = null);

    final unit = _isMl ? 'ml' : 'g';
    final servingLabel = _servingGrams % 1 == 0
        ? '${_servingGrams.toStringAsFixed(0)}$unit'
        : '${_servingGrams.toStringAsFixed(1)}$unit';

    final food = FoodItem(
      name: name,
      brandOrSource: 'Custom',
      servingSize: servingLabel,
      calories: per100Cal * _scale,
      protein: (per100Protein ?? 0) * _scale,
      carbs: (per100Carbs ?? 0) * _scale,
      fats: (per100Fats ?? 0) * _scale,
      category: 'Custom',
      isCustom: true,
      per100Calories: per100Cal,
      per100Protein: per100Protein ?? 0,
      per100Carbs: per100Carbs ?? 0,
      per100Fats: per100Fats ?? 0,
      baseGrams: 100,
      fiberG: double.tryParse(_fiberCtrl.text.trim()) == null
          ? null
          : _scaled(_fiberCtrl),
      sugarG: double.tryParse(_sugarCtrl.text.trim()) == null
          ? null
          : _scaled(_sugarCtrl),
      sodiumMg: double.tryParse(_sodiumCtrl.text.trim()) == null
          ? null
          : _scaled(_sodiumCtrl),
      ironMg: double.tryParse(_ironCtrl.text.trim()) == null
          ? null
          : _scaled(_ironCtrl),
      calciumMg: double.tryParse(_calciumCtrl.text.trim()) == null
          ? null
          : _scaled(_calciumCtrl),
      vitaminCMg: double.tryParse(_vitCCtrl.text.trim()) == null
          ? null
          : _scaled(_vitCCtrl),
      vitaminDMcg: double.tryParse(_vitDCtrl.text.trim()) == null
          ? null
          : _scaled(_vitDCtrl),
      vitaminB12Mcg: double.tryParse(_vitB12Ctrl.text.trim()) == null
          ? null
          : _scaled(_vitB12Ctrl),
    );

    AppStateProvider.of(context).addCustomFood(food);
    Navigator.of(context).pop(food);
  }

  @override
  Widget build(BuildContext context) {
    final unit = _isMl ? 'ml' : 'g';
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: const Text(
          'Add Custom Food',
          style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            _label('Name'),
            _textField(_nameCtrl, hint: 'e.g. Homemade Lassi'),
            const SizedBox(height: 20),
            _label('Measured in'),
            Row(
              children: [
                Expanded(
                  child: _unitChip('Grams (g)', !_isMl, () => setState(() => _isMl = false)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _unitChip('Milliliters (ml)', _isMl, () => setState(() => _isMl = true)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Per 100$unit',
                    style: const TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Look this up from a nutrition label or database, then we\'ll scale it to your actual serving.',
                    style: const TextStyle(color: kTextSecondary, fontSize: 12, height: 1.3),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: _macroField('Calories', _per100CalCtrl, 'kcal')),
                      const SizedBox(width: 10),
                      Expanded(child: _macroField('Protein', _per100ProteinCtrl, 'g')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _macroField('Carbs', _per100CarbsCtrl, 'g')),
                      const SizedBox(width: 10),
                      Expanded(child: _macroField('Fats', _per100FatsCtrl, 'g')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _label('Your Serving Size'),
            _textField(_servingGramsCtrl, hint: '100', suffix: unit, keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kAccent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _computedStat('Cal', _scaled(_per100CalCtrl), ''),
                  _computedStat('Protein', _scaled(_per100ProteinCtrl), 'g'),
                  _computedStat('Carbs', _scaled(_per100CarbsCtrl), 'g'),
                  _computedStat('Fats', _scaled(_per100FatsCtrl), 'g'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => setState(() => _showMicros = !_showMicros),
              child: Text(
                _showMicros ? 'HIDE MICRONUTRIENTS' : 'ADD MICRONUTRIENTS (OPTIONAL)',
                style: const TextStyle(color: kSuccess, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            if (_showMicros) ...[
              const SizedBox(height: 8),
              Text(
                'Per 100$unit — leave blank for anything you don\'t know.',
                style: const TextStyle(color: kTextSecondary, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _macroField('Fiber', _fiberCtrl, 'g')),
                  const SizedBox(width: 10),
                  Expanded(child: _macroField('Sugar', _sugarCtrl, 'g')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _macroField('Sodium', _sodiumCtrl, 'mg')),
                  const SizedBox(width: 10),
                  Expanded(child: _macroField('Iron', _ironCtrl, 'mg')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _macroField('Calcium', _calciumCtrl, 'mg')),
                  const SizedBox(width: 10),
                  Expanded(child: _macroField('Vitamin C', _vitCCtrl, 'mg')),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _macroField('Vitamin D', _vitDCtrl, 'mcg')),
                  const SizedBox(width: 10),
                  Expanded(child: _macroField('Vitamin B12', _vitB12Ctrl, 'mcg')),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: kAccent, fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _computedStat(String label, double value, String unit) {
    return Column(
      children: [
        Text(
          value.round().toString(),
          style: const TextStyle(color: kAccent, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text('$label$unit', style: const TextStyle(color: kTextSecondary, fontSize: 11)),
      ],
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(color: kTextSecondary, fontSize: 13, fontWeight: FontWeight.w600),
        ),
      );

  Widget _textField(
    TextEditingController ctrl, {
    String? hint,
    String? suffix,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: const TextStyle(color: kTextPrimary),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: kTextMuted),
        filled: true,
        fillColor: kCardColor,
        suffixText: suffix,
        suffixStyle: const TextStyle(color: kTextMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
    );
  }

  Widget _macroField(String label, TextEditingController ctrl, String unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: kTextSecondary, fontSize: 11)),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: kTextPrimary, fontSize: 14),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            filled: true,
            fillColor: kCardColorLight,
            isDense: true,
            suffixText: unit,
            suffixStyle: const TextStyle(color: kTextMuted, fontSize: 11),
            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _unitChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? kAccent.withValues(alpha: 0.15) : kCardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? kAccent : Colors.transparent),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? kAccent : kTextSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
