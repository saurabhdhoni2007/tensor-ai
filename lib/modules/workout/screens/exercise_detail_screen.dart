import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../widgets/smart_timer.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final String exerciseLine; 
  
  const ExerciseDetailScreen({super.key, required this.exerciseLine});

  String get exerciseName {
    final parts = exerciseLine.split('-');
    if (parts.isNotEmpty) return parts[0].trim();
    return exerciseLine;
  }
  
  String get repScheme {
    final parts = exerciseLine.split('-');
    if (parts.length > 1) return parts.sublist(1).join('-').trim();
    return "Complete sets";
  }

  String get targetedMuscle {
    final name = exerciseName.toLowerCase();
    
    // Core (Must be before Legs so 'leg raise' goes to Core)
    if (name.contains("plank") || name.contains("crunch") || name.contains("core") || name.contains("sit-up") || name.contains("situp") || name.contains("leg raise") || name.contains("abs") || name.contains("ab ")) return "Core";
    // Legs (Must include hamstring, glute, quad)
    if (name.contains("squat") || name.contains("leg") || name.contains("calf") || name.contains("lunge") || name.contains("hamstring") || name.contains("quad") || name.contains("glute") || name.contains("thigh") || name.contains("step-up") || name.contains("deadlift")) return "Legs";
    // Back
    if (name.contains("pull-up") || name.contains("pullup") || name.contains("chin-up") || name.contains("row") || name.contains("lat") || name.contains("pulldown") || name.contains("back")) return "Back";
    // Chest
    if (name.contains("chest") || name.contains("bench press") || name.contains("fly") || name.contains("push-up") || name.contains("pushup") || name.contains("pec") || name.contains("push up")) return "Chest";
    // Shoulders
    if (name.contains("shoulder") || name.contains("overhead") || name.contains("lateral raise") || name.contains("front raise") || name.contains("military") || name.contains("deltoid") || name.contains("shrug")) return "Shoulders";
    // Triceps
    if (name.contains("tricep") || name.contains("skull") || name.contains("tricep extension") || name.contains("pushdown") || name.contains("dip")) return "Triceps";
    // Biceps (Must be last so 'Leg Curl' or 'Hamstring Curl' doesn't hit here first)
    if (name.contains("bicep") || name.contains("curl")) return "Biceps";
    
    // General fallbacks
    if (name.contains("press")) {
      if (name.contains("bench")) return "Chest";
      return "Shoulders"; 
    }
    
    return "Full Body";
  }

  String get gifUrl {
    final name = exerciseName.toLowerCase();
    
    // Most specific first! (Multi-word matches)
    if (name.contains("leg extension") || name.contains("quad extension")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/LEG-EXTENSION.gif";
    if (name.contains("leg curl") || name.contains("hamstring curl") || name.contains("hamstring")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Leg-Curl.gif";
    if (name.contains("lat pulldown") || name.contains("pulldown")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Lat-Pulldown.gif";
    if (name.contains("pushdown") || name.contains("tricep extension")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Pushdown.gif";
    if (name.contains("lateral raise") || name.contains("side raise")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Lateral-Raise.gif";
    if (name.contains("incline") && name.contains("press")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Incline-Barbell-Bench-Press.gif";
    if (name.contains("dumbbell press") && !name.contains("shoulder")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Press.gif";
    if (name.contains("barbell curl")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Curl.gif";

    // General keyword matches
    if (name.contains("bench press") || name.contains("chest press")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Bench-Press.gif";
    if (name.contains("push up") || name.contains("pushup") || name.contains("push-up")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Push-Up.gif";
    if (name.contains("squat")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/BARBELL-SQUAT.gif";
    if (name.contains("deadlift")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Deadlift.gif";
    if (name.contains("pull up") || name.contains("pullup") || name.contains("chin up") || name.contains("chin-up")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Pull-up.gif";
    if (name.contains("row")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Row.gif";
    if (name.contains("curl")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Curl.gif";
    if (name.contains("plank") || name.contains("core") || name.contains("crunch") || name.contains("sit-up") || name.contains("situp") || name.contains("abs")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/plank.gif";
    if (name.contains("lunge")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Lunge.gif";
    if (name.contains("fly") || name.contains("peck deck") || name.contains("pec")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Fly.gif";
    if ((name.contains("press") && name.contains("shoulder")) || name.contains("overhead press") || name.contains("military press") || name.contains("arnold press")) return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Shoulder-Press.gif";
    
    // Fallback exactly to the robust muscle mapping
    final muscle = targetedMuscle;
    if (muscle == "Chest") return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Bench-Press.gif";
    if (muscle == "Back") return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Row.gif";
    if (muscle == "Legs") return "https://fitnessprogramer.com/wp-content/uploads/2021/02/BARBELL-SQUAT.gif";
    if (muscle == "Biceps") return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Curl.gif";
    if (muscle == "Triceps") return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Triceps-Dips.gif";
    if (muscle == "Shoulders") return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Shoulder-Press.gif";
    if (muscle == "Core") return "https://fitnessprogramer.com/wp-content/uploads/2021/02/plank.gif";
    
    return "https://fitnessprogramer.com/wp-content/uploads/2021/02/Push-Up.gif"; // Reliable fallback
  }

  Widget _buildBodyHeatmap() {
    String? frontHighlightId;
    String? backHighlightId;

    final muscle = targetedMuscle;
    if (muscle == "Chest") frontHighlightId = "4";
    if (muscle == "Back") backHighlightId = "12";
    if (muscle == "Legs") { frontHighlightId = "10"; backHighlightId = "11"; }
    if (muscle == "Biceps") frontHighlightId = "1";
    if (muscle == "Triceps") backHighlightId = "5";
    if (muscle == "Shoulders") frontHighlightId = "2";
    if (muscle == "Core") frontHighlightId = "6";

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      width: double.infinity,
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Front Body
                SizedBox(
                  height: 230,
                  width: 120,
                  child: Stack(
                    children: [
                      SvgPicture.network(
                        "https://wger.de/static/images/muscles/muscular_system_front.svg",
                        fit: BoxFit.contain,
                        headers: const {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'},
                      ),
                      if (frontHighlightId != null)
                        SvgPicture.network(
                          "https://wger.de/static/images/muscles/main/muscle-$frontHighlightId.svg",
                          fit: BoxFit.contain,
                          headers: const {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'},
                        ),
                    ],
                  ),
                ),
                // Back Body
                SizedBox(
                  height: 230,
                  width: 120,
                  child: Stack(
                    children: [
                      SvgPicture.network(
                        "https://wger.de/static/images/muscles/muscular_system_back.svg",
                        fit: BoxFit.contain,
                        headers: const {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'},
                      ),
                      if (backHighlightId != null)
                        SvgPicture.network(
                          "https://wger.de/static/images/muscles/main/muscle-$backHighlightId.svg",
                          fit: BoxFit.contain,
                          headers: const {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'},
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Target Muscle: $targetedMuscle", 
            style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        title: const Text("Exercise Guide", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(exerciseName, style: const TextStyle(color: kAccent, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(repScheme.replaceAll('\n', ' | '), style: const TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w600)),
            
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                gifUrl, 
                height: 200, 
                width: double.infinity, 
                fit: BoxFit.cover,
                headers: const {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/114.0.0.0'},
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 200, width: double.infinity, color: kCardColorLight,
                  child: const Center(child: Text("Form Video Loading...", style: TextStyle(color: Colors.grey))),
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            const Text("Target Muscle Heatmap", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildBodyHeatmap(),

            const SizedBox(height: 24),
            const SmartTimer(initialSeconds: 90),
          ],
        ),
      ),
    );
  }
}
