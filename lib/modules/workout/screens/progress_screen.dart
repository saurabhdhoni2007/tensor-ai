import 'package:flutter/material.dart';
import '../../../services/app_data_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  bool isLoading = true;

  double currentWeight = 65;
  double goalWeight = 70;

  int totalWorkouts = 0;
  int streak = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final savedWeight = await AppDataService.getWeight();

    final savedGoalWeight = await AppDataService.getGoalWeight();

    final savedTotalWorkouts = await AppDataService.getTotalWorkouts();

    final savedStreak = await AppDataService.getStreak();

    if (!mounted) return;

    setState(() {
      currentWeight = savedWeight;
      goalWeight = savedGoalWeight;
      totalWorkouts = savedTotalWorkouts;
      streak = savedStreak;
      isLoading = false;
    });
  }

  double get goalProgress {
    const startWeight = 60.0;

    final totalGoal = goalWeight - startWeight;

    if (totalGoal <= 0) {
      return 0;
    }

    final gained = currentWeight - startWeight;

    return (gained / totalGoal).clamp(0.0, 1.0);
  }

  Future<void> updateWeight() async {
    final controller = TextEditingController(
      text: currentWeight.toStringAsFixed(1),
    );

    final newWeight = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF151515),
          title: const Text(
            'Update Weight',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter weight in kg',
              hintStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFF222222),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () {
                final value = double.tryParse(controller.text.trim());

                if (value != null && value > 20 && value < 300) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text(
                'SAVE',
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

    if (newWeight == null) return;

    final name = await AppDataService.getName();
    final height = await AppDataService.getHeight();

    await AppDataService.saveProfile(
      name: name,
      weight: newWeight,
      height: height,
      goalWeight: goalWeight,
    );

    await loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0C),
        elevation: 0,
        title: const Text(
          'Progress',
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
              onRefresh: loadData,
              color: const Color(0xFFC8F135),
              backgroundColor: const Color(0xFF151515),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151515),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'WEIGHT GOAL',
                            style: TextStyle(
                              color: Color(0xFFC8F135),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Current',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${currentWeight.toStringAsFixed(1)} KG',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 27,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: Colors.grey,
                              ),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Goal',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${goalWeight.toStringAsFixed(1)} KG',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 27,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: goalProgress,
                              minHeight: 10,
                              backgroundColor: const Color(0xFF252525),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFFC8F135),
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            '${(goalProgress * 100).toInt()}% of goal journey',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 18),

                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton.icon(
                              onPressed: updateWeight,
                              icon: const Icon(Icons.edit_rounded),
                              label: const Text(
                                'UPDATE WEIGHT',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFC8F135),
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Your Activity',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _activityCard(
                            icon: Icons.fitness_center_rounded,
                            value: '$totalWorkouts',
                            title: 'Total Workouts',
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _activityCard(
                            icon: Icons.local_fire_department_rounded,
                            value: '$streak Days',
                            title: 'Current Streak',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151515),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 25,
                            backgroundColor: Color(0xFF252525),
                            child: Icon(
                              Icons.trending_up_rounded,
                              color: Color(0xFFC8F135),
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Keep Moving',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  totalWorkouts == 0
                                      ? 'Complete your first workout to start tracking progress.'
                                      : 'You have completed $totalWorkouts workouts. Stay consistent!',
                                  style: const TextStyle(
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
    );
  }

  Widget _activityCard({
    required IconData icon,
    required String value,
    required String title,
  }) {
    return Container(
      height: 135,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFC8F135), size: 25),

          const SizedBox(height: 12),

          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}
