import 'package:flutter/material.dart';
import '../../../services/app_data_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isLoading = true;

  String name = 'Sourabh';
  double weight = 65;
  double height = 170;
  double goalWeight = 70;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final savedName = await AppDataService.getName();
    final savedWeight = await AppDataService.getWeight();
    final savedHeight = await AppDataService.getHeight();
    final savedGoalWeight = await AppDataService.getGoalWeight();

    if (!mounted) return;

    setState(() {
      name = savedName;
      weight = savedWeight;
      height = savedHeight;
      goalWeight = savedGoalWeight;
      isLoading = false;
    });
  }

  double get bmi {
    if (height <= 0) return 0;

    final heightInMeter = height / 100;

    return weight / (heightInMeter * heightInMeter);
  }

  String get bmiStatus {
    if (bmi < 18.5) {
      return 'Underweight';
    }

    if (bmi < 25) {
      return 'Healthy';
    }

    if (bmi < 30) {
      return 'Overweight';
    }

    return 'High BMI';
  }

  Future<void> editProfile() async {
    final nameController = TextEditingController(
      text: name,
    );

    final weightController = TextEditingController(
      text: weight.toStringAsFixed(1),
    );

    final heightController = TextEditingController(
      text: height.toStringAsFixed(0),
    );

    final goalController = TextEditingController(
      text: goalWeight.toStringAsFixed(1),
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF151515),
          title: const Text(
            'Edit Profile',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _editField(
                  controller: nameController,
                  label: 'Name',
                  icon: Icons.person_rounded,
                ),

                const SizedBox(height: 12),

                _editField(
                  controller: weightController,
                  label: 'Weight (kg)',
                  icon: Icons.monitor_weight_rounded,
                  isNumber: true,
                ),

                const SizedBox(height: 12),

                _editField(
                  controller: heightController,
                  label: 'Height (cm)',
                  icon: Icons.height_rounded,
                  isNumber: true,
                ),

                const SizedBox(height: 12),

                _editField(
                  controller: goalController,
                  label: 'Goal Weight (kg)',
                  icon: Icons.flag_rounded,
                  isNumber: true,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),

            TextButton(
              onPressed: () async {
                final newName = nameController.text.trim();

                final newWeight = double.tryParse(
                  weightController.text.trim(),
                );

                final newHeight = double.tryParse(
                  heightController.text.trim(),
                );

                final newGoalWeight = double.tryParse(
                  goalController.text.trim(),
                );

                if (newName.isEmpty ||
                    newWeight == null ||
                    newHeight == null ||
                    newGoalWeight == null) {
                  return;
                }

                if (newWeight < 20 ||
                    newWeight > 300 ||
                    newHeight < 100 ||
                    newHeight > 250 ||
                    newGoalWeight < 20 ||
                    newGoalWeight > 300) {
                  return;
                }

                await AppDataService.saveProfile(
                  name: newName,
                  weight: newWeight,
                  height: newHeight,
                  goalWeight: newGoalWeight,
                );

                if (!dialogContext.mounted) return;

                Navigator.pop(
                  dialogContext,
                  true,
                );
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

    if (saved == true) {
      await loadProfile();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile updated successfully ✓',
          ),
        ),
      );
    }
  }

  Widget _editField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(
              decimal: true,
            )
          : TextInputType.text,
      style: const TextStyle(
        color: Colors.white,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: Colors.grey,
        ),
        prefixIcon: Icon(
          icon,
          color: const Color(0xFFC8F135),
        ),
        filled: true,
        fillColor: const Color(0xFF222222),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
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
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadProfile,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFFC8F135),
            ),
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFC8F135),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                18,
                10,
                18,
                30,
              ),
              child: Column(
                children: [
                  Container(
                    width: 105,
                    height: 105,
                    decoration: const BoxDecoration(
                      color: Color(0xFFC8F135),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.black,
                      size: 58,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'ZenFit Athlete',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 25),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFC8F135), Color(0xFF90B020)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Tensor Score", style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                            Text("8,450", style: TextStyle(color: Colors.black, fontSize: 32, fontWeight: FontWeight.bold)),
                            Text("Elite Rank", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Icon(Icons.military_tech_rounded, size: 64, color: Colors.black.withValues(alpha: 0.2)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          value:
                              '${weight.toStringAsFixed(1)} kg',
                          title: 'Weight',
                          icon: Icons.monitor_weight_rounded,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _infoCard(
                          value:
                              '${height.toStringAsFixed(0)} cm',
                          title: 'Height',
                          icon: Icons.height_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          value: bmi.toStringAsFixed(1),
                          title: 'BMI',
                          icon: Icons.analytics_rounded,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _infoCard(
                          value:
                              '${goalWeight.toStringAsFixed(1)} kg',
                          title: 'Goal',
                          icon: Icons.flag_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151515),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF222222),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.favorite_rounded,
                            color: Color(0xFFC8F135),
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'BMI Status',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                bmiStatus,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Text(
                          bmi.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Color(0xFFC8F135),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: editProfile,
                      icon: const Icon(
                        Icons.edit_rounded,
                      ),
                      label: const Text(
                        'EDIT PROFILE',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFC8F135),
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _infoCard({
    required String value,
    required String title,
    required IconData icon,
  }) {
    return Container(
      height: 125,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: const Color(0xFFC8F135),
            size: 22,
          ),

          const SizedBox(height: 9),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
