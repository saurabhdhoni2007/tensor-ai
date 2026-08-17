// lib/widgets/full_nutrition_panel.dart
//
// FullNutritionPanel: expandable "Full Nutrition" card for the diary,
// showing the day's micronutrient totals (fiber, sugar, sodium, iron,
// calcium, Vitamin C/D/B12). Basic macros (calories/protein/carbs/fat)
// stay free and live on NutritionOverviewCard — this panel is gated
// behind AppState.isPremium: non-premium users see a blurred preview and
// an upsell CTA instead of real numbers.

import 'dart:ui';

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/colors.dart';

class FullNutritionPanel extends StatefulWidget {
  const FullNutritionPanel({super.key});

  @override
  State<FullNutritionPanel> createState() => _FullNutritionPanelState();
}

class _FullNutritionPanelState extends State<FullNutritionPanel> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    return Container(
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.spa_rounded, color: kSuccess, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Full Nutrition',
                    style: TextStyle(
                      color: kTextPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!appState.isPremium) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: kWarning.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'PREMIUM',
                        style: TextStyle(
                          color: kWarning,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Icon(
                    _expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    color: kTextMuted,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: appState.isPremium
                  ? _grid(appState)
                  : _lockedPreview(context, appState),
            ),
        ],
      ),
    );
  }

  Widget _grid(AppState appState) {
    final rows = <_MicroRow>[
      _MicroRow('Fiber', appState.totalFiberG, 'g'),
      _MicroRow('Sugar', appState.totalSugarG, 'g'),
      _MicroRow('Sodium', appState.totalSodiumMg, 'mg'),
      _MicroRow('Iron', appState.totalIronMg, 'mg'),
      _MicroRow('Calcium', appState.totalCalciumMg, 'mg'),
      _MicroRow('Vitamin C', appState.totalVitaminCMg, 'mg'),
      _MicroRow('Vitamin D', appState.totalVitaminDMcg, 'mcg'),
      _MicroRow('Vitamin B12', appState.totalVitaminB12Mcg, 'mcg'),
    ];

    if (!appState.hasAnyMicronutrientData) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No micronutrient data yet for today\'s logged foods. Custom '
          'foods with micronutrients filled in will show up here.',
          style: TextStyle(color: kTextSecondary, fontSize: 12.5, height: 1.4),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.8,
      mainAxisSpacing: 6,
      crossAxisSpacing: 12,
      children: rows.map((r) => _microTile(r)).toList(),
    );
  }

  Widget _microTile(_MicroRow r) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: kCardColorLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.label, style: const TextStyle(color: kTextSecondary, fontSize: 11)),
          const SizedBox(height: 2),
          Text(
            '${r.value.toStringAsFixed(r.value < 10 ? 1 : 0)} ${r.unit}',
            style: const TextStyle(
              color: kTextPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _lockedPreview(BuildContext context, AppState appState) {
    return Column(
      children: [
        Stack(
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: IgnorePointer(child: _grid(appState)),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: kCardColor.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.lock_rounded, color: kTextSecondary, size: 22),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Unlock fiber, sugar, sodium, iron, calcium & vitamin tracking with Premium.',
          textAlign: TextAlign.center,
          style: TextStyle(color: kTextSecondary, fontSize: 12.5, height: 1.4),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () {
            appState.setPremium(true);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Premium unlocked (demo)')),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: kWarning,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Upgrade to Premium', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class _MicroRow {
  final String label;
  final double value;
  final String unit;
  const _MicroRow(this.label, this.value, this.unit);
}
