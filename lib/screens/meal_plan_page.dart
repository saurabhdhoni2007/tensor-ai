// lib/screens/meal_plan_page.dart
//
// MealPlanPage: the hub's "Meal Plan" destination. Two tabs:
//   - Templates: browse kMealPlanTemplates, optionally filtered by goal
//     and diet type, each opening a read-only MealPlanDetailPage. From
//     there, users can "Add to Today" a given day directly into their
//     diary — there is no separate custom weekly-plan-building flow.
//   - Diary: today's logged meals & macros (see DietDashboard, wired in
//     as Part B of this restructure). Placeholder for now.

import 'package:flutter/material.dart';

import '../data/meal_plan_templates.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/meal_plan_card.dart';
import 'diet_dashboard.dart';
import 'meal_plan_detail_page.dart';

class MealPlanPage extends StatefulWidget {
  const MealPlanPage({super.key});

  @override
  State<MealPlanPage> createState() => _MealPlanPageState();
}

class _MealPlanPageState extends State<MealPlanPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  Goal? _goalFilter;
  DietType? _dietFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<MealPlanTemplate> get _filteredTemplates {
    return kMealPlanTemplates.where((t) {
      if (_goalFilter != null && t.goalTag != _goalFilter) return false;
      if (_dietFilter != null && t.dietType != _dietFilter) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: const Text(
          'Meal Plan',
          style: TextStyle(
            color: kTextPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: kAccent,
          unselectedLabelColor: kTextSecondary,
          indicatorColor: kAccent,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'Templates'),
            Tab(text: 'Diary'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [
            _templatesTab(context, appState),
            _diaryTab(context, appState),
          ],
        ),
      ),
    );
  }

  Widget _templatesTab(BuildContext context, AppState appState) {
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              _filterChip(
                label: 'All Goals',
                selected: _goalFilter == null,
                onTap: () => setState(() => _goalFilter = null),
              ),
              ...Goal.values.map(
                (g) => _filterChip(
                  label: g.label,
                  selected: _goalFilter == g,
                  onTap: () => setState(
                    () => _goalFilter = _goalFilter == g ? null : g,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(width: 1, color: kTextMuted.withValues(alpha: 0.2)),
              const SizedBox(width: 8),
              _filterChip(
                label: 'Any Diet',
                selected: _dietFilter == null,
                onTap: () => setState(() => _dietFilter = null),
              ),
              ...DietType.values.map(
                (d) => _filterChip(
                  label: d.label,
                  selected: _dietFilter == d,
                  onTap: () => setState(
                    () => _dietFilter = _dietFilter == d ? null : d,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _filteredTemplates.isEmpty
              ? const Center(
                  child: Text(
                    'No templates match those filters.',
                    style: TextStyle(color: kTextSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: _filteredTemplates.length,
                  itemBuilder: (context, i) {
                    final template = _filteredTemplates[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: MealPlanCard(
                        template: template,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MealPlanDetailPage.template(
                              template,
                              onNavigateToDiary: () {
                                Navigator.of(context).pop();
                                setState(() => _tabController.index = 1);
                              },
                            ),
                          ),
                        ),
                        onUsePlan: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MealPlanDetailPage.template(
                              template,
                              onNavigateToDiary: () {
                                Navigator.of(context).pop();
                                setState(() => _tabController.index = 1);
                              },
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _diaryTab(BuildContext context, AppState appState) {
    return const DietDashboard();
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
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
  }
}
