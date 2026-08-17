import 'package:shared_preferences/shared_preferences.dart';

class AppDataService {
  static const String _workoutDateKey = 'workout_date';
  static const String _totalWorkoutsKey = 'total_workouts';
  static const String _streakKey = 'current_streak';
  static const String _lastWorkoutDateKey = 'last_workout_date';

  static const String _nameKey = 'user_name';
  static const String _weightKey = 'current_weight';
  static const String _heightKey = 'user_height';
  static const String _goalWeightKey = 'goal_weight';

  // ---------------- AI Workout ----------------

  static const String _aiWorkoutTitleKey = 'ai_workout_title';
  static const String _aiWorkoutExercisesKey = 'ai_workout_exercises';

  static String _dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  static Future<bool> isWorkoutCompletedToday() async {
    final prefs = await SharedPreferences.getInstance();

    final savedDate = prefs.getString(_workoutDateKey);
    final today = _dateKey(DateTime.now());

    return savedDate == today;
  }

  static Future<int> getTotalWorkouts() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_totalWorkoutsKey) ?? 0;
  }

  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_streakKey) ?? 0;
  }

  static Future<void> completeWorkout() async {
    final prefs = await SharedPreferences.getInstance();

    final now = DateTime.now();
    final today = _dateKey(now);

    final savedWorkoutDate = prefs.getString(_workoutDateKey);

    if (savedWorkoutDate == today) {
      return;
    }

    int totalWorkouts = prefs.getInt(_totalWorkoutsKey) ?? 0;
    int streak = prefs.getInt(_streakKey) ?? 0;

    final lastWorkoutDateString =
        prefs.getString(_lastWorkoutDateKey);

    if (lastWorkoutDateString != null) {
      final lastWorkoutDate =
          DateTime.tryParse(lastWorkoutDateString);

      if (lastWorkoutDate != null) {
        final currentDate = DateTime(
          now.year,
          now.month,
          now.day,
        );

        final previousDate = DateTime(
          lastWorkoutDate.year,
          lastWorkoutDate.month,
          lastWorkoutDate.day,
        );

        final difference =
            currentDate.difference(previousDate).inDays;

        if (difference == 1) {
          streak++;
        } else if (difference > 1) {
          streak = 1;
        }
      }
    } else {
      streak = 1;
    }

    totalWorkouts++;

    await prefs.setString(
      _workoutDateKey,
      today,
    );

    await prefs.setString(
      _lastWorkoutDateKey,
      now.toIso8601String(),
    );

    await prefs.setInt(
      _totalWorkoutsKey,
      totalWorkouts,
    );

    await prefs.setInt(
      _streakKey,
      streak,
    );
  }

  static Future<String> getName() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_nameKey) ?? 'Sourabh';
  }

  static Future<double> getWeight() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getDouble(_weightKey) ?? 65.0;
  }

  static Future<double> getHeight() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getDouble(_heightKey) ?? 170.0;
  }

  static Future<double> getGoalWeight() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getDouble(_goalWeightKey) ?? 70.0;
  }

  static Future<void> saveProfile({
    required String name,
    required double weight,
    required double height,
    required double goalWeight,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _nameKey,
      name,
    );

    await prefs.setDouble(
      _weightKey,
      weight,
    );

    await prefs.setDouble(
      _heightKey,
      height,
    );

    await prefs.setDouble(
      _goalWeightKey,
      goalWeight,
    );
  }

  // ===========================
  // AI WORKOUT METHODS
  // ===========================

  static Future<void> saveAIWorkout({
    required String title,
    required List<String> exercises,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _aiWorkoutTitleKey,
      title,
    );

    await prefs.setStringList(
      _aiWorkoutExercisesKey,
      exercises,
    );
  }

  static Future<String?> getAIWorkoutTitle() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(
      _aiWorkoutTitleKey,
    );
  }

  static Future<List<String>> getAIWorkoutExercises() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList(
          _aiWorkoutExercisesKey,
        ) ??
        [];
  }

  static Future<bool> hasAIWorkout() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getStringList(
      _aiWorkoutExercisesKey,
    );

    return data != null && data.isNotEmpty;
  }

  static Future<void> clearAIWorkout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(
      _aiWorkoutTitleKey,
    );

    await prefs.remove(
      _aiWorkoutExercisesKey,
    );
  }
}