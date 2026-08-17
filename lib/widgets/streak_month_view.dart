// lib/widgets/streak_month_view.dart
//
// StreakMonthView: defaults to a 7-day week strip centered on the selected
// date; tapping the header expands it into a full month grid. Filled dot =
// logged, empty ring = not logged, flame overlay = part of the active
// streak counting back from today. Tapping any date sets AppState's
// selectedDate and reloads that day's diary.
//
// Past dates remain editable (selectedDate just changes which day
// mealLogs resolves to) — future dates are shown but not selectable.

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/colors.dart';

class StreakMonthView extends StatefulWidget {
  const StreakMonthView({super.key});

  @override
  State<StreakMonthView> createState() => _StreakMonthViewState();
}

class _StreakMonthViewState extends State<StreakMonthView> {
  bool _expanded = false;

  DateTime _dateKey(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final today = _dateKey(DateTime.now());

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: kWarning,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  '${appState.currentStreak}-day streak',
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Icon(
                  _expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: kTextMuted,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _expanded
              ? _monthGrid(appState, today)
              : _weekStrip(appState, today),
        ],
      ),
    );
  }

  Widget _weekStrip(AppState appState, DateTime today) {
    final start = today.subtract(Duration(days: today.weekday - 1));
    final days = List.generate(7, (i) => start.add(Duration(days: i)));
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: days.map((d) => _dayDot(appState, d, today)).toList(),
    );
  }

  Widget _monthGrid(AppState appState, DateTime today) {
    final firstOfMonth = DateTime(appState.selectedDate.year, appState.selectedDate.month, 1);
    final daysInMonth = DateTime(firstOfMonth.year, firstOfMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1; // Monday = 1

    final cells = <Widget>[];
    for (var i = 0; i < leadingBlanks; i++) {
      cells.add(const SizedBox());
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(firstOfMonth.year, firstOfMonth.month, day);
      cells.add(_dayDot(appState, date, today, compact: true));
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left_rounded, color: kTextSecondary),
              onPressed: () => appState.selectDate(
                DateTime(firstOfMonth.year, firstOfMonth.month - 1, 1),
              ),
            ),
            Text(
              _monthLabel(firstOfMonth),
              style: const TextStyle(
                color: kTextPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right_rounded, color: kTextSecondary),
              onPressed: () => appState.selectDate(
                DateTime(firstOfMonth.year, firstOfMonth.month + 1, 1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cells,
        ),
      ],
    );
  }

  Widget _dayDot(
    AppState appState,
    DateTime date,
    DateTime today, {
    bool compact = false,
  }) {
    final key = _dateKey(date);
    final isFuture = key.isAfter(today);
    final logged = appState.isLoggedOn(key);
    final isSelected = key == _dateKey(appState.selectedDate);
    final isStreak = logged && !isFuture &&
        !key.isAfter(today) &&
        _isPartOfStreak(appState, key, today);

    return GestureDetector(
      onTap: isFuture ? null : () => appState.selectDate(key),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 4 : 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!compact)
              Text(
                _weekdayLetter(date.weekday),
                style: const TextStyle(color: kTextMuted, fontSize: 10),
              ),
            if (!compact) const SizedBox(height: 4),
            Container(
              width: compact ? 30 : 32,
              height: compact ? 30 : 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: logged
                    ? (isStreak ? kWarning : kAccent)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? kTextPrimary
                      : (logged ? Colors.transparent : kTextMuted.withValues(alpha: 0.4)),
                  width: isSelected ? 2 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '${date.day}',
                style: TextStyle(
                  color: logged ? Colors.white : (isFuture ? kTextMuted : kTextSecondary),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isPartOfStreak(AppState appState, DateTime day, DateTime today) {
    var d = today;
    while (!d.isBefore(day)) {
      if (!appState.isLoggedOn(d)) return false;
      if (d == day) return true;
      d = d.subtract(const Duration(days: 1));
    }
    return false;
  }

  String _weekdayLetter(int weekday) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return letters[weekday - 1];
  }

  String _monthLabel(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[d.month - 1]} ${d.year}';
  }
}
