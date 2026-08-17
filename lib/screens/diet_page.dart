// lib/screens/diet_page.dart
//
// DietPage: the "Diet" bottom-nav tab. Opens straight into DietHubPage —
// there is no more first-time gate here. A brand-new user with no
// UserProfile yet still sees the hub; the Goal card (and the Diary empty
// state) prompt them to set up their profile via GoalPage's "Calculate My
// RDI" flow instead of a separate mandatory setup screen.

import 'package:flutter/material.dart';

import 'diet_hub_page.dart';

class DietPage extends StatelessWidget {
  const DietPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DietHubPage();
  }
}
