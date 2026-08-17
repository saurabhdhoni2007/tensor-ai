// lib/widgets/ai_analysis_sheet.dart
//
// The "AI Diet Analysis" feature: a trigger button and a bottom sheet that
// displays a nutrition summary, deficiency breakdown, smart recommendations,
// and a goal score. All the actual scoring/recommendation math lives in
// logic/diet_analysis.dart — this file is presentation only.

import 'package:flutter/material.dart';

import '../logic/diet_analysis.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';

class AiAnalysisButton extends StatelessWidget {
  const AiAnalysisButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => showAiDietAnalysis(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: kAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
        ),
        icon: const Icon(Icons.auto_awesome_rounded),
        label: const Text(
          'Generate AI Diet Analysis',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }
}

void showAiDietAnalysis(BuildContext context) {
  final appState = AppStateProvider.of(context);
  final profile = appState.profile;
  if (profile == null) return;

  final summaryText = buildNutritionSummary(appState);
  final gaps = computeMacroGaps(appState, profile);
  final recommendations = generateRecommendations(gaps);
  final score = computeGoalScore(appState, profile);

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: kCardColor,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (ctx, scrollController) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: ListView(
              controller: scrollController,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: kTextMuted,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: const [
                    Icon(Icons.auto_awesome, color: kAccent),
                    SizedBox(width: 10),
                    Text(
                      'AI Diet Analysis',
                      style: TextStyle(
                        color: kTextPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  "Based on today's logged intake",
                  style: TextStyle(color: kTextSecondary, fontSize: 13),
                ),
                const SizedBox(height: 20),
                GoalScoreBadge(score: score),
                const SizedBox(height: 20),
                _AnalysisCard(
                  title: 'Nutrition Summary',
                  icon: Icons.receipt_long_rounded,
                  color: kSuccess,
                  child: Text(
                    summaryText,
                    style: const TextStyle(
                      color: kTextPrimary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _AnalysisCard(
                  title: 'Deficiency Analysis',
                  icon: Icons.trending_down_rounded,
                  color: kAccent,
                  child: Column(
                    children: [
                      DeficiencyRow(
                        label: 'Calories',
                        remaining: gaps.calorieGap,
                        unit: 'kcal',
                      ),
                      DeficiencyRow(
                        label: 'Protein',
                        remaining: gaps.proteinGap,
                        unit: 'g',
                      ),
                      DeficiencyRow(
                        label: 'Carbohydrates',
                        remaining: gaps.carbGap,
                        unit: 'g',
                      ),
                      DeficiencyRow(
                        label: 'Fat',
                        remaining: gaps.fatGap,
                        unit: 'g',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _AnalysisCard(
                  title: 'Smart Recommendations',
                  icon: Icons.lightbulb_rounded,
                  color: kWarning,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: recommendations
                        .map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '•  ',
                                  style: TextStyle(
                                    color: kWarning,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    r,
                                    style: const TextStyle(
                                      color: kTextPrimary,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      );
    },
  );
}

class _AnalysisCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;

  const _AnalysisCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCardColorLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class DeficiencyRow extends StatelessWidget {
  final String label;
  final double remaining;
  final String unit;

  const DeficiencyRow({
    super.key,
    required this.label,
    required this.remaining,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final threshold = unit == 'kcal' ? 50.0 : 5.0;
    final isOptimal = remaining.abs() < threshold;
    final isOver = remaining < 0;
    final color = isOptimal ? kSuccess : (isOver ? kWarning : kAccent);
    final icon = isOptimal
        ? Icons.check_circle_rounded
        : (isOver ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded);
    final text = isOptimal
        ? 'Optimal'
        : '${remaining.abs().round()} $unit ${isOver ? 'over' : 'remaining'}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: kTextPrimary, fontSize: 14),
            ),
          ),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class GoalScoreBadge extends StatelessWidget {
  final int score;
  const GoalScoreBadge({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color color;
    if (score >= 85) {
      label = 'Excellent';
      color = kSuccess;
    } else if (score >= 65) {
      label = 'Good';
      color = kWarning;
    } else {
      label = 'Needs Improvement';
      color = kAccent;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: score / 100),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 6,
                    backgroundColor: const Color(0xFF26262C),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                Text(
                  '$score',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Goal Score',
                  style: TextStyle(color: kTextSecondary, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Based on protein, calories, balance, meal timing, food quality & hydration.',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
