// lib/widgets/macro_percent_tile.dart
//
// MacroPercentTile: one row in the "Macronutrient Goals" section of the
// Goal screen — name + gram subtitle on the left, an editable numeric box
// on the right (percentage or grams depending on [showGrams]).

import 'package:flutter/material.dart';

import '../theme/colors.dart';

class MacroPercentTile extends StatefulWidget {
  final String name;
  final double grams;
  final double percent; // 0-100
  final Color color;
  final bool showGrams; // false = editing %, true = editing grams directly
  final double totalCalories;
  final double caloriesPerGram; // 4 for carb/protein, 9 for fat
  final ValueChanged<double> onPercentChanged; // always reports back as 0-100

  const MacroPercentTile({
    super.key,
    required this.name,
    required this.grams,
    required this.percent,
    required this.color,
    required this.showGrams,
    required this.totalCalories,
    required this.caloriesPerGram,
    required this.onPercentChanged,
  });

  @override
  State<MacroPercentTile> createState() => _MacroPercentTileState();
}

class _MacroPercentTileState extends State<MacroPercentTile> {
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _displayValue());
  }

  @override
  void didUpdateWidget(covariant MacroPercentTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the field in sync if the parent recalculated values elsewhere
    // (e.g. another tile's edit shifted totals) and this field isn't focused.
    final newValue = _displayValue();
    if (_ctrl.text != newValue && !_focused) {
      _ctrl.text = newValue;
    }
  }

  bool _focused = false;

  String _displayValue() {
    final v = widget.showGrams ? widget.grams : widget.percent;
    return v.round().toString();
  }

  void _handleSubmit(String text) {
    final parsed = double.tryParse(text.trim());
    if (parsed == null) {
      setState(() => _ctrl.text = _displayValue());
      return;
    }
    double percent;
    if (widget.showGrams) {
      final cals = parsed * widget.caloriesPerGram;
      percent = widget.totalCalories <= 0
          ? 0
          : (cals / widget.totalCalories) * 100.0;
    } else {
      percent = parsed;
    }
    widget.onPercentChanged(percent.clamp(0, 100).toDouble());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 5, right: 10),
            decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.grams.round()}g',
                  style: const TextStyle(color: kTextSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          Focus(
            onFocusChange: (has) {
              _focused = has;
              if (!has) _handleSubmit(_ctrl.text);
            },
            child: SizedBox(
              width: 72,
              child: TextField(
                controller: _ctrl,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(),
                style: const TextStyle(color: kTextPrimary, fontSize: 16),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: kCardColorLight,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: _handleSubmit,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 20,
            child: Text(
              widget.showGrams ? 'g' : '%',
              style: const TextStyle(color: kTextSecondary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
