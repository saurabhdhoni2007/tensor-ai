import 'package:flutter/material.dart';
import '../../../services/app_data_service.dart';
import '../widgets/smart_timer.dart';
import '../services/overload_service.dart';
import 'vision_camera_screen.dart';
import 'exercise_detail_screen.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final Map<int, Map<String, dynamic>> workoutPlan = {
    1: {
      "day": "MON",
      "title": "CHEST + TRICEPS",
      "exercises": [
        "Bench Press - 4 x 10",
        "Incline Dumbbell Press - 4 x 12",
        "Chest Fly - 3 x 15",
        "Dips - 3 x 12",
        "Tricep Pushdown - 3 x 15",
        "Overhead Extension - 3 x 12",
      ],
    },
    2: {
      "day": "TUE",
      "title": "BACK + BICEPS",
      "exercises": [
        "Pull Ups - 4 x 10",
        "Lat Pulldown - 4 x 12",
        "Barbell Row - 4 x 10",
        "Seated Cable Row - 3 x 12",
        "Barbell Curl - 3 x 12",
        "Hammer Curl - 3 x 15",
      ],
    },
    3: {
      "day": "WED",
      "title": "SHOULDER DAY",
      "exercises": [
        "Warm Up - 5 min",
        "Shoulder Press - 4 x 12",
        "Lateral Raise - 4 x 15",
        "Front Raise - 3 x 12",
        "Rear Delt Fly - 4 x 15",
        "Dumbbell Shrugs - 4 x 20",
      ],
    },
    4: {
      "day": "THU",
      "title": "LEG DAY",
      "exercises": [
        "Squats - 4 x 10",
        "Leg Press - 4 x 12",
        "Leg Extension - 3 x 15",
        "Hamstring Curl - 3 x 15",
        "Calf Raise - 4 x 20",
        "Walking Lunges - 3 x 20",
      ],
    },
    5: {
      "day": "FRI",
      "title": "ARMS DAY",
      "exercises": [
        "Barbell Curl - 3 x 12",
        "Hammer Curl - 3 x 12",
        "Preacher Curl - 3 x 12",
        "Tricep Pushdown - 3 x 15",
        "Skull Crusher - 3 x 12",
        "Cable Extension - 3 x 15",
      ],
    },
    6: {
      "day": "SAT",
      "title": "FULL BODY",
      "exercises": [
        "Deadlift - 4 x 8",
        "Bench Press - 4 x 10",
        "Pull Ups - 4 x 10",
        "Squats - 4 x 10",
        "Shoulder Press - 3 x 12",
        "Plank - 60 sec",
      ],
    },
    7: {
      "day": "SUN",
      "title": "RECOVERY DAY",
      "exercises": [
        "30 min Walk",
        "Full Body Stretch - 15 min",
        "Foam Rolling - 10 min",
        "Drink 3L Water",
        "Sleep 8 Hours",
      ],
    },
  };

  int selectedDay = DateTime.now().weekday;

  List<String> exercises = [];
  List<bool> completed = [];

  bool workoutSaved = false;
  bool isLoading = true;
  bool isAIWorkout = false;
String aiWorkoutTitle = "";

 String get workoutTitle {

  if (isAIWorkout) {
    return aiWorkoutTitle;
  }

  return workoutPlan[selectedDay]!["title"] as String;
}

  double get progress {
    if (exercises.isEmpty) return 0;

    final done = completed.where((item) => item).length;

    return done / exercises.length;
  }

  @override
  void initState() {
    super.initState();
    loadWorkout();
  }

  Future<void> loadWorkout() async {
    final hasAIWorkout =
    await AppDataService.hasAIWorkout();

if (hasAIWorkout &&
    selectedDay == DateTime.now().weekday) {

  isAIWorkout = true;

  aiWorkoutTitle =
      await AppDataService.getAIWorkoutTitle() ?? "";

  exercises =
      await AppDataService.getAIWorkoutExercises();

} else {

  isAIWorkout = false;

  exercises = List<String>.from(
    workoutPlan[selectedDay]!["exercises"],
  );
  exercises = OverloadService.calculateOverload(exercises);
}

    completed = List.generate(
      exercises.length,
      (_) => false,
    );

    final isToday = selectedDay == DateTime.now().weekday;

    bool saved = false;

    if (isToday) {
      saved = await AppDataService.isWorkoutCompletedToday();
    }

    if (!mounted) return;

    setState(() {
      workoutSaved = saved;

      if (saved) {
        completed = List.generate(
          exercises.length,
          (_) => true,
        );
      }

      isLoading = false;
    });
  }

  Future<void> changeDay(int day) async {
    setState(() {
      selectedDay = day;
      isLoading = true;
    });

    await loadWorkout();
  }

  Future<void> finishWorkout() async {
    final isToday = selectedDay == DateTime.now().weekday;

    if (!isToday) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "You can only save today's workout.",
          ),
        ),
      );

      return;
    }

    await AppDataService.completeWorkout();
    if (isAIWorkout) {
  await AppDataService.clearAIWorkout();
}

    if (!mounted) return;

    setState(() {
      workoutSaved = true;
    });

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF151515),
          title: const Text(
            "🎉 Workout Completed!",
            style: TextStyle(
              color: Colors.white,
            ),
          ),
          content: Text(
            "$workoutTitle completed successfully.\n\nYour workout and streak have been saved.",
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                "DONE",
                style: TextStyle(
                  color: Color(0xFFC8F135),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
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
          "Weekly Workout",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.center_focus_strong_rounded, color: Color(0xFFC8F135)),
            tooltip: "Tensor Vision (AI Form Check)",
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const VisionCameraScreen()));
            },
          )
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFC8F135),
              ),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                8,
                16,
                12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 64,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 7,
                      itemBuilder: (context, index) {
                        final day = index + 1;
                        final selected = selectedDay == day;
                        final today =
                            DateTime.now().weekday == day;

                        return GestureDetector(
                          onTap: () => changeDay(day),
                          child: Container(
                            width: 58,
                            margin: const EdgeInsets.only(
                              right: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFC8F135)
                                  : const Color(0xFF151515),
                              borderRadius:
                                  BorderRadius.circular(16),
                              border: today && !selected
                                  ? Border.all(
                                      color: const Color(
                                        0xFFC8F135,
                                      ),
                                    )
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                workoutPlan[day]!["day"],
                                style: TextStyle(
                                  color: selected
                                      ? Colors.black
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    workoutTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    workoutSaved
                        ? "WORKOUT SAVED ✓"
                        : "${(progress * 100).toInt()}% COMPLETED",
                    style: TextStyle(
                      color: workoutSaved
                          ? const Color(0xFFC8F135)
                          : Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 9,
                      backgroundColor:
                          const Color(0xFF222222),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(
                        Color(0xFFC8F135),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),
                  const SmartTimer(),
                  const SizedBox(height: 22),

                  const Text(
                    "Exercises",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: ListView.builder(
                      itemCount: exercises.length,
                      itemBuilder: (context, index) {
                                                return GestureDetector(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => ExerciseDetailScreen(exerciseLine: exercises[index])));
                          },
                          child: Container(
                            margin: const EdgeInsets.only(
                              bottom: 10,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF151515),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: completed[index],
                                  activeColor:
                                      const Color(0xFFC8F135),
                                  checkColor: Colors.black,
                                  side: const BorderSide(
                                    color: Colors.grey,
                                  ),
                                  onChanged: workoutSaved
                                      ? null
                                      : (value) {
                                          setState(() {
                                            completed[index] =
                                                value ?? false;
                                          });
                                        },
                                ),

                                const SizedBox(width: 4),

                                Expanded(
                                  child: Text(
                                    exercises[index],
                                    style: TextStyle(
                                      color: completed[index]
                                          ? Colors.grey
                                          : Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      decoration: completed[index]
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                      decorationColor: Colors.grey,
                                    ),
                                  ),
                                ),

                                if (completed[index])
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFFC8F135),
                                    size: 20,
                                  ),
                                if (!completed[index])
                                  const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: completed.every(
                        (item) => item,
                      )
                          ? workoutSaved
                              ? null
                              : finishWorkout
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFC8F135),
                        disabledBackgroundColor:
                            workoutSaved
                                ? const Color(0xFF26320D)
                                : const Color(0xFF252525),
                        foregroundColor: Colors.black,
                        disabledForegroundColor:
                            workoutSaved
                                ? const Color(0xFFC8F135)
                                : Colors.grey,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(
                        workoutSaved
                            ? "WORKOUT COMPLETED ✓"
                            : "FINISH WORKOUT",
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
               ],
              ),
            ),
    );
  }
}