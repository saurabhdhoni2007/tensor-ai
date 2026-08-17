import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../../../services/gemini_service.dart';
import '../../../services/app_data_service.dart';

class AIWorkoutGeneratorScreen extends StatefulWidget {
  const AIWorkoutGeneratorScreen({super.key});

  @override
  State<AIWorkoutGeneratorScreen> createState() => _AIWorkoutGeneratorScreenState();
}

class _AIWorkoutGeneratorScreenState extends State<AIWorkoutGeneratorScreen> {
  String selectedTime = "45 Min";
  String selectedSoreness = "None";
  String selectedGoal = "Muscle Gain";
  bool isGenerating = false;
  String generatedWorkout = "";

  List<String> parsedExercises = [];

  void generateWorkout() async {
    setState(() {
      isGenerating = true;
      generatedWorkout = "";
      parsedExercises = [];
    });
    
    final prompt = "I have $selectedTime to workout. My current muscle soreness is: $selectedSoreness. My goal is $selectedGoal. Generate a workout routine.";
    final response = await GeminiService.ask(prompt);
    
    List<String> exercises = [];
    final lines = response.split('\n');
    for (var line in lines) {
      final trimmed = line.trim();
      // Remove bold markdown tags
      final cleanLine = trimmed.replaceAll('**', '');
      
      // Check for bullet points (-, *) or numbered lists (1., 2.)
      if (cleanLine.startsWith('-') || cleanLine.startsWith('*')) {
        exercises.add(cleanLine.substring(1).trim());
      } else if (RegExp(r'^\d+\.\s').hasMatch(cleanLine)) {
        // Find first space after number to extract exercise name
        final firstSpace = cleanLine.indexOf(' ');
        if (firstSpace != -1) {
          exercises.add(cleanLine.substring(firstSpace + 1).trim());
        }
      }
    }
    
    setState(() {
      isGenerating = false;
      generatedWorkout = response;
      parsedExercises = exercises;
    });
  }

  void saveAsTodayWorkout() async {
    if (parsedExercises.isEmpty) return;
    await AppDataService.saveAIWorkout(title: "AI Custom Plan", exercises: parsedExercises);
    if (mounted) Navigator.pop(context);
  }

  Widget _buildOption(String title, List<String> options, String selectedValue, Function(String) onSelect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final isSelected = opt == selectedValue;
            return ChoiceChip(
              label: Text(opt),
              selected: isSelected,
              selectedColor: kAccent,
              backgroundColor: kCardColorLight,
              labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.white),
              onSelected: (val) {
                if (val) onSelect(opt);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: const Text('AI Generator', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOption("Time Available", ["15 Min", "30 Min", "45 Min", "60+ Min"], selectedTime, (val) => setState(() => selectedTime = val)),
            _buildOption("Muscle Soreness", ["None", "Chest", "Legs", "Back", "Shoulders"], selectedSoreness, (val) => setState(() => selectedSoreness = val)),
            _buildOption("Primary Goal", ["Muscle Gain", "Fat Loss", "Endurance", "Recovery"], selectedGoal, (val) => setState(() => selectedGoal = val)),
            
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isGenerating ? null : generateWorkout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kAccent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isGenerating 
                  ? const CircularProgressIndicator(color: Colors.black) 
                  : const Text("Generate Routine", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            
            if (generatedWorkout.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text("Your AI Routine", style: TextStyle(color: kAccent, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16)),
                child: Text(generatedWorkout, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5)),
              ),
              if (parsedExercises.isNotEmpty) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: saveAsTodayWorkout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("SAVE AS TODAY'S WORKOUT", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                )
              ]
            ]
          ],
        ),
      ),
    );
  }
}
