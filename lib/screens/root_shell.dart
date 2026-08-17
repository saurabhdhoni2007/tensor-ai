import 'package:flutter/material.dart';

import '../theme/colors.dart';
import 'diet_page.dart';
import '../modules/workout/screens/workout_screen.dart';
import '../modules/workout/screens/home_screen.dart';
import '../modules/mental_state/mental_state_screen.dart';
import '../modules/workout/screens/ai_coach_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static final List<Widget> _pages = <Widget>[
    const HomeScreen(),
    const DietPage(),
    MoodChart(),
    const AICoachScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: kCardColor,
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: _index,
            onTap: (i) => setState(() => _index = i),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: kAccent,
            unselectedItemColor: kTextSecondary,
            showUnselectedLabels: true,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.fitness_center_rounded),
                label: 'Workout',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.restaurant_rounded),
                label: 'Diet',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.psychology_rounded),
                label: 'Mental',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.smart_toy_rounded),
                label: 'AI Coach',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
