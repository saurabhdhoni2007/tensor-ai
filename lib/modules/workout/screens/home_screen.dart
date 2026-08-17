import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../services/app_data_service.dart';
import 'workout_screen.dart';
import 'ai_workout_generator.dart';
import '../widgets/muscle_heatmap.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoading = true;
  bool workoutCompleted = false;

  int streak = 0;
  int totalWorkouts = 0;

  String name = 'Sourabh';
  double weight = 65;
  double goalWeight = 70;
  String aiWorkoutTitle = "";
  bool hasAIWorkout = false;
  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final savedWorkoutCompleted =
        await AppDataService.isWorkoutCompletedToday();

    final savedStreak = await AppDataService.getStreak();

    final savedTotalWorkouts = await AppDataService.getTotalWorkouts();

    final savedName = await AppDataService.getName();

    final savedWeight = await AppDataService.getWeight();

    final savedGoalWeight = await AppDataService.getGoalWeight();
    final savedAIWorkout =
             await AppDataService.getAIWorkoutTitle() ?? "";

    final hasWorkout = await AppDataService.hasAIWorkout();

    if (!mounted) return;

    setState(() {
      workoutCompleted = savedWorkoutCompleted;
      streak = savedStreak;
      totalWorkouts = savedTotalWorkouts;
      name = savedName;
      weight = savedWeight;
      goalWeight = savedGoalWeight;
      aiWorkoutTitle = savedAIWorkout;
      hasAIWorkout = hasWorkout;
      isLoading = false;
    });
  }

  Future<void> openWorkout() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WorkoutScreen()),
    );

    await loadData();
  }

  String get greeting {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good Morning';
    }

    if (hour < 17) {
      return 'Good Afternoon';
    }

    return 'Good Evening';
  }

  String get todayWorkout {
    switch (DateTime.now().weekday) {
      case 1:
        return 'CHEST + TRICEPS';

      case 2:
        return 'BACK + BICEPS';

      case 3:
        return 'SHOULDER DAY';

      case 4:
        return 'LEG DAY';

      case 5:
        return 'ARMS DAY';

      case 6:
        return 'FULL BODY';

      case 7:
        return 'RECOVERY DAY';

      default:
        return 'WORKOUT';
    }
  }

  Widget _buildGlassmorphicGoal() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFC8F135).withOpacity(0.3), width: 1.5),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFC8F135).withOpacity(0.15),
            Colors.white.withOpacity(0.05),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC8F135).withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: -5,
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Daily Activity",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.auto_graph_rounded,
                      color: const Color(0xFFC8F135),
                    )
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMacroRing("Streak", "$streak", streak / 30, Icons.local_fire_department_rounded),
                    _buildMacroRing("Workouts", "$totalWorkouts", (totalWorkouts % 10) / 10, Icons.fitness_center_rounded),
                    _buildMacroRing("Weight", "${weight.toStringAsFixed(0)}", weight / goalWeight, Icons.monitor_weight_rounded),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMacroRing(String label, String value, double progress, IconData icon) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 70,
              height: 70,
              child: CircularProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                strokeWidth: 6,
                backgroundColor: Colors.white.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFFC8F135)),
              ),
            ),
            Icon(icon, color: Colors.white, size: 28),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0C),
        elevation: 0,
        title: const Text(
          'Tensor AI',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFC8F135)),
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC8F135)),
            )
          : RefreshIndicator(
              color: const Color(0xFFC8F135),
              backgroundColor: const Color(0xFF151515),
              onRefresh: loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$greeting 👋',
                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151515),
                        borderRadius: BorderRadius.circular(22),
                        border: workoutCompleted
                            ? Border.all(
                                color: const Color(0xFFC8F135),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            workoutCompleted
                                ? 'TODAY COMPLETED ✓'
                                : "TODAY'S PLAN",
                            style: const TextStyle(
                              color: Color(0xFFC8F135),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            hasAIWorkout ? aiWorkoutTitle : todayWorkout,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            hasAIWorkout
                                ? 'Your AI generated workout is ready.'
                                : workoutCompleted
                                ? 'Great work! Your workout is saved.'
                                : 'Complete your workout and keep the streak alive.',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 18),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: openWorkout,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFC8F135),
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: Text(
                                hasAIWorkout
                                    ? 'START AI WORKOUT'
                                    : workoutCompleted
                                    ? 'VIEW WORKOUT'
                                    : 'START WORKOUT',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    _buildGlassmorphicGoal(),
                    
                    const MuscleHeatmap(),
                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151515),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFF222222),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Color(0xFFC8F135),
                              size: 28,
                            ),
                          ),

                          const SizedBox(width: 14),

                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tensor AI Coach',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Ask about workouts, recovery and muscle gain.',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFC8F135),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AIWorkoutGeneratorScreen()),
          ).then((_) => loadData());
        },
        child: const Icon(Icons.smart_toy_rounded, color: Colors.black),
      ),
    );
  }

}
