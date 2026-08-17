import 'package:flutter/material.dart';
import 'ai_services.dart';
import '../../../theme/colors.dart';

class AIChatWidget extends StatefulWidget {
  final String moodHistory;
  const AIChatWidget({super.key, required this.moodHistory});

  @override
  State<AIChatWidget> createState() => _AIChatWidgetState();
}

class _AIChatWidgetState extends State<AIChatWidget> {
  String _insight = "Loading your wellness insight...";

  @override
  void initState() {
    super.initState();
    _loadInsight();
  }

  Future<void> _loadInsight() async {
    try {
      final service = AIService();
      final insight = await service.getMoodInsights(widget.moodHistory);
      setState(() => _insight = insight);
    } catch (e) {
      setState(() => _insight = "Could not load insight. Please check your API key.");
    }
  }

  @override
Widget build(BuildContext context) {
  return SizedBox(
    height: 300, // Give the card a defined height
    child: Card(
      color: kCardColor,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Wellness Insight", style: TextStyle(fontWeight: FontWeight.bold, color: kAccent)),
            const SizedBox(height: 8),
            Expanded( // Now this will work because it's inside a constrained height
              child: SingleChildScrollView(
                child: Text(_insight, style: const TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}