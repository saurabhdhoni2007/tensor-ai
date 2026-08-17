// lib/screens/placeholder_pages.dart
//
// Placeholder screens for the Workout and Progress tabs (not yet built out).

import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// A generic "coming soon" style page. Used both by the bottom-nav
/// placeholders below and, temporarily, by [DietHubPage] destinations that
/// haven't been built out yet (Meal Plan, My Recipes, Goal).
class GenericComingSoonPage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String message;

  const GenericComingSoonPage({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: kCardColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: kAccent, size: 48),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: kTextSecondary, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String message;

  const _PlaceholderPage({
    required this.title,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: kCardColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: kAccent, size: 48),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: kTextSecondary, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WorkoutPlaceholderPage extends StatelessWidget {
  const WorkoutPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderPage(
      title: 'Workout',
      icon: Icons.fitness_center_rounded,
      message: 'Your personalized workout plans are coming soon.',
    );
  }
}

class ProgressPlaceholderPage extends StatelessWidget {
  const ProgressPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderPage(
      title: 'Progress',
      icon: Icons.show_chart_rounded,
      message: 'Track your body composition and performance trends here soon.',
    );
  }
}
