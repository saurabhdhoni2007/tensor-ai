import 'package:flutter/material.dart';
import '../../../theme/colors.dart';

class MuscleHeatmap extends StatelessWidget {
  const MuscleHeatmap({super.key});

  Widget _buildMuscleStat(String name, double fatigueLevel) {
    Color barColor = fatigueLevel > 0.75 ? Colors.redAccent : fatigueLevel > 0.4 ? kWarning : kSuccess;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              Text("${(fatigueLevel * 100).toInt()}% Fatigue", style: TextStyle(color: barColor, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fatigueLevel,
              backgroundColor: kCardColorLight,
              color: barColor,
              minHeight: 8,
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.accessibility_new_rounded, color: kAccent),
              SizedBox(width: 10),
              Text("Live Muscle Fatigue", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          _buildMuscleStat("Chest & Triceps", 0.85),
          _buildMuscleStat("Back & Biceps", 0.40),
          _buildMuscleStat("Legs & Core", 0.15),
          _buildMuscleStat("Shoulders", 0.65),
          
          const SizedBox(height: 12),
          const Text("AI Suggestion: Avoid heavy chest exercises today. Focus on Legs or active recovery.", style: TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}
