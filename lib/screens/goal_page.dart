// lib/screens/goal_page.dart
//
// GoalPage: the single place to set up AND edit everything that drives
// calorie/macro targets — reachable any time from the Diet Hub's "Goal"
// card. It now doubles as first-time profile setup: if AppState.profile
// is still null (fresh install, nothing saved yet) the "About You" section
// collects age/gender/height/weight/activity/goal right here instead of a
// separate mandatory setup screen. Hitting "Calculate My RDI" (or just
// "Save") builds a UserProfile from those fields via Mifflin-St Jeor and
// persists it to AppState — it stays saved and pre-filled every time the
// user reopens this screen, until they change something and save again.

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/macro_percent_tile.dart';

class GoalPage extends StatefulWidget {
  const GoalPage({super.key});

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  // "About You" fields — pre-filled from the saved profile if one exists,
  // otherwise sensible defaults. Always editable, so this screen also
  // serves as the biometrics editor later on.
  final TextEditingController _ageCtrl = TextEditingController();
  final TextEditingController _heightCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  Gender _gender = Gender.male;
  Goal _goal = Goal.maintenance;
  ActivityLevel _activity = ActivityLevel.moderate;
  String? _aboutError;

  TextEditingController? _caloriesCtrl;

  double _carbPct = 50;
  double _proteinPct = 20;
  double _fatPct = 30;
  bool _showGrams = false;

  bool _showRdiCalculator = false;
  TextEditingController? _targetWeightCtrl;
  double _weeklyRateKg = -0.5;

  bool _hadProfileAtOpen = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final existing = AppStateProvider.of(context).profile;
    _hadProfileAtOpen = existing != null;

    if (existing != null) {
      _ageCtrl.text = existing.age.toString();
      _heightCtrl.text = existing.heightCm.round().toString();
      _weightCtrl.text = existing.weightKg.round().toString();
      _gender = existing.gender;
      _goal = existing.goal;
      _activity = existing.activityLevel;
    } else {
      // First-time defaults — the user overwrites these before saving.
      _ageCtrl.text = '25';
      _heightCtrl.text = '170';
      _weightCtrl.text = '70';
    }

    final baseline = existing ?? _fieldsAsProfile();
    _caloriesCtrl = TextEditingController(
      text: baseline.targetCalories.round().toString(),
    );
    final split = baseline.effectiveMacroSplit;
    _carbPct = (split['carb'] ?? 0.5) * 100;
    _proteinPct = (split['protein'] ?? 0.2) * 100;
    _fatPct = (split['fat'] ?? 0.3) * 100;
    _targetWeightCtrl = TextEditingController(
      text: (baseline.targetWeightKg ?? baseline.weightKg).round().toString(),
    );
    _weeklyRateKg = baseline.weeklyRateKg ?? -0.5;
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _caloriesCtrl?.dispose();
    _targetWeightCtrl?.dispose();
    super.dispose();
  }

  /// Basic biometrics parsed from the "About You" fields, falling back to
  /// the saved profile's values (or first-time defaults) for anything that
  /// doesn't parse yet — used to keep the calorie preview live as the user
  /// types, without blocking on validation until they actually hit Save.
  int get _age => int.tryParse(_ageCtrl.text.trim()) ?? 25;
  double get _height => double.tryParse(_heightCtrl.text.trim()) ?? 170;
  double get _weight => double.tryParse(_weightCtrl.text.trim()) ?? 70;

  /// Builds a UserProfile purely from the current "About You" + Goal
  /// fields (no calorie/macro overrides) — the baseline TDEE engine reads
  /// from this whenever there's no saved profile yet, or to preview how
  /// edited biometrics would change targets.
  UserProfile _fieldsAsProfile() {
    final existing = AppStateProvider.of(context).profile;
    return UserProfile(
      age: _age,
      gender: _gender,
      heightCm: _height,
      weightKg: _weight,
      goal: _goal,
      activityLevel: _activity,
      targetWeightKg: existing?.targetWeightKg,
      weeklyRateKg: existing?.weeklyRateKg,
      macroSplitOverride: existing?.macroSplitOverride,
    );
  }

  double get _totalCalories =>
      double.tryParse(_caloriesCtrl!.text) ?? _fieldsAsProfile().targetCalories;

  /// Rebalances the other two macros proportionally so the split still
  /// sums to 100 after [changed] is set to [newPct].
  void _updateMacro(String changed, double newPct) {
    newPct = newPct.clamp(0, 100).toDouble();
    setState(() {
      switch (changed) {
        case 'carb':
          final remaining = 100 - newPct;
          final otherSum = _proteinPct + _fatPct;
          if (otherSum <= 0) {
            _proteinPct = remaining / 2;
            _fatPct = remaining / 2;
          } else {
            _proteinPct = remaining * (_proteinPct / otherSum);
            _fatPct = remaining * (_fatPct / otherSum);
          }
          _carbPct = newPct;
          break;
        case 'protein':
          final remaining = 100 - newPct;
          final otherSum = _carbPct + _fatPct;
          if (otherSum <= 0) {
            _carbPct = remaining / 2;
            _fatPct = remaining / 2;
          } else {
            _carbPct = remaining * (_carbPct / otherSum);
            _fatPct = remaining * (_fatPct / otherSum);
          }
          _proteinPct = newPct;
          break;
        case 'fat':
          final remaining = 100 - newPct;
          final otherSum = _carbPct + _proteinPct;
          if (otherSum <= 0) {
            _carbPct = remaining / 2;
            _proteinPct = remaining / 2;
          } else {
            _carbPct = remaining * (_carbPct / otherSum);
            _proteinPct = remaining * (_proteinPct / otherSum);
          }
          _fatPct = newPct;
          break;
      }
    });
  }

  bool _validateAbout() {
    final age = int.tryParse(_ageCtrl.text.trim());
    final height = double.tryParse(_heightCtrl.text.trim());
    final weight = double.tryParse(_weightCtrl.text.trim());
    if (age == null || age <= 0 || age > 100) {
      setState(() => _aboutError = 'Please enter a valid age.');
      return false;
    }
    if (height == null || height <= 0 || height > 260) {
      setState(() => _aboutError = 'Please enter a valid height in cm.');
      return false;
    }
    if (weight == null || weight <= 0 || weight > 300) {
      setState(() => _aboutError = 'Please enter a valid weight in kg.');
      return false;
    }
    setState(() => _aboutError = null);
    return true;
  }

  void _applyRdi() {
    if (!_validateAbout()) return;
    final targetWeight = double.tryParse(_targetWeightCtrl!.text.trim());
    final trial = _fieldsAsProfile().copyWith(
      targetWeightKg: targetWeight,
      weeklyRateKg: _weeklyRateKg,
      clearCalorieOverride: true,
    );
    setState(() {
      _caloriesCtrl!.text = trial.targetCalories.round().toString();
    });
  }

  void _save() {
    if (!_validateAbout()) return;

    final calories = double.tryParse(_caloriesCtrl!.text.trim());
    if (calories == null || calories < 800) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid calorie target (800+).')),
      );
      return;
    }
    final pctSum = _carbPct + _proteinPct + _fatPct;
    final normalized = pctSum <= 0
        ? {'carb': 0.5, 'protein': 0.2, 'fat': 0.3}
        : {
            'carb': _carbPct / pctSum,
            'protein': _proteinPct / pctSum,
            'fat': _fatPct / pctSum,
          };

    final appState = AppStateProvider.of(context);
    final existing = appState.profile;

    final updated = UserProfile(
      age: _age,
      gender: _gender,
      heightCm: _height,
      weightKg: _weight,
      goal: _goal,
      activityLevel: _activity,
      targetWeightKg: double.tryParse(_targetWeightCtrl!.text.trim()),
      weeklyRateKg: _showRdiCalculator ? _weeklyRateKg : existing?.weeklyRateKg,
      calorieOverride: calories,
      macroSplitOverride: normalized,
    );
    appState.setProfile(updated);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final carbGrams = (_totalCalories * (_carbPct / 100)) / 4.0;
    final proteinGrams = (_totalCalories * (_proteinPct / 100)) / 4.0;
    final fatGrams = (_totalCalories * (_fatPct / 100)) / 9.0;

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: Text(
          _hadProfileAtOpen ? 'Goal' : 'Set Up Your Goal',
          style: const TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(
                color: kTextPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            if (!_hadProfileAtOpen) ...[
              const Text(
                'We use this to calculate your personalized calorie & macro '
                'targets using the Mifflin-St Jeor formula.',
                style: TextStyle(color: kTextSecondary, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 16),
            ],
            _sectionLabel('About You'),
            const Divider(height: 24),
            _genderSelector(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _numberField('Age', _ageCtrl, 'yrs')),
                const SizedBox(width: 10),
                Expanded(child: _numberField('Height', _heightCtrl, 'cm')),
                const SizedBox(width: 10),
                Expanded(child: _numberField('Weight', _weightCtrl, 'kg')),
              ],
            ),
            const SizedBox(height: 14),
            _goalSelector(),
            const SizedBox(height: 14),
            _activitySelector(),
            if (_aboutError != null) ...[
              const SizedBox(height: 10),
              Text(_aboutError!, style: const TextStyle(color: kAccent, fontSize: 13)),
            ],
            const SizedBox(height: 24),
            Container(height: 8, color: kCardColorLight),
            const SizedBox(height: 20),
            _sectionLabel('Calorie Goal'),
            const Divider(height: 24),
            Row(
              children: [
                const Text(
                  'Calories',
                  style: TextStyle(
                    color: kTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: _caloriesCtrl,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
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
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                const Text('cal', style: TextStyle(color: kTextSecondary)),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Calculate your Recommended Daily Intake or RDI to give you '
              'a daily calorie target to achieve your goal weight.',
              style: TextStyle(color: kTextSecondary, fontSize: 13.5, height: 1.4),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() => _showRdiCalculator = !_showRdiCalculator),
                child: Text(
                  _showRdiCalculator ? 'HIDE CALCULATOR' : 'CALCULATE MY RDI',
                  style: const TextStyle(
                    color: kSuccess,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            if (_showRdiCalculator) _rdiCalculatorCard(),
            const SizedBox(height: 10),
            Container(height: 8, color: kCardColorLight),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionLabel('Macronutrient Goals'),
                TextButton(
                  onPressed: () => setState(() => _showGrams = !_showGrams),
                  child: Text(
                    _showGrams ? 'USE PERCENT' : 'USE GRAMS',
                    style: const TextStyle(
                      color: kSuccess,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 12),
            MacroPercentTile(
              name: 'Carbohydrate',
              grams: carbGrams,
              percent: _carbPct,
              color: kAccent,
              showGrams: _showGrams,
              totalCalories: _totalCalories,
              caloriesPerGram: 4,
              onPercentChanged: (v) => _updateMacro('carb', v),
            ),
            const Divider(height: 1),
            MacroPercentTile(
              name: 'Protein',
              grams: proteinGrams,
              percent: _proteinPct,
              color: kSuccess,
              showGrams: _showGrams,
              totalCalories: _totalCalories,
              caloriesPerGram: 4,
              onPercentChanged: (v) => _updateMacro('protein', v),
            ),
            const Divider(height: 1),
            MacroPercentTile(
              name: 'Fat',
              grams: fatGrams,
              percent: _fatPct,
              color: kFatColor,
              showGrams: _showGrams,
              totalCalories: _totalCalories,
              caloriesPerGram: 9,
              onPercentChanged: (v) => _updateMacro('fat', v),
            ),
            const SizedBox(height: 8),
            Text(
              '${(_carbPct + _proteinPct + _fatPct).round()}% allocated',
              style: TextStyle(
                color: (_carbPct + _proteinPct + _fatPct).round() == 100
                    ? kTextSecondary
                    : kWarning,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: const TextStyle(
          color: kSuccess,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      );

  Widget _numberField(String label, TextEditingController ctrl, String suffix) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: kTextSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.center,
          style: const TextStyle(color: kTextPrimary),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            filled: true,
            fillColor: kCardColorLight,
            isDense: true,
            suffixText: suffix,
            suffixStyle: const TextStyle(color: kTextMuted, fontSize: 11),
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _genderSelector() {
    return Row(
      children: Gender.values.map((g) {
        final selected = _gender == g;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _gender = g),
            child: Container(
              margin: EdgeInsets.only(right: g == Gender.male ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: selected ? kAccent.withValues(alpha: 0.15) : kCardColorLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: selected ? kAccent : Colors.transparent),
              ),
              alignment: Alignment.center,
              child: Text(
                g.label,
                style: TextStyle(
                  color: selected ? kAccent : kTextSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _goalSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Goal', style: TextStyle(color: kTextSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: Goal.values.map((g) {
            final selected = _goal == g;
            return GestureDetector(
              onTap: () => setState(() => _goal = g),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? kAccent : kCardColorLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  g.label,
                  style: TextStyle(
                    color: selected ? Colors.white : kTextSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _activitySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Activity Level', style: TextStyle(color: kTextSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Column(
          children: ActivityLevel.values.map((a) {
            final selected = _activity == a;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () => setState(() => _activity = a),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: selected ? kAccent.withValues(alpha: 0.15) : kCardColorLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: selected ? kAccent : Colors.transparent),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: selected ? kAccent : kTextMuted,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          a.label,
                          style: TextStyle(
                            color: selected ? kTextPrimary : kTextSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _rdiCalculatorCard() {
    final isLoss = _weeklyRateKg < 0;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardColorLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Target Weight',
            style: TextStyle(color: kTextSecondary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _targetWeightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: kTextPrimary),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: kCardColor,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    suffixText: 'kg',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            isLoss
                ? 'Lose ${_weeklyRateKg.abs().toStringAsFixed(2)} kg / week'
                : (_weeklyRateKg == 0
                    ? 'Maintain current weight'
                    : 'Gain ${_weeklyRateKg.abs().toStringAsFixed(2)} kg / week'),
            style: const TextStyle(
              color: kTextPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Slider(
            value: _weeklyRateKg,
            min: -1.0,
            max: 0.5,
            divisions: 30,
            activeColor: kSuccess,
            onChanged: (v) => setState(() => _weeklyRateKg = v),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: _applyRdi,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kSuccess,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Apply to Calories'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
