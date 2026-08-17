import 'dart:convert';
import 'package:http/http.dart' as http;
import '../env/secrets.dart';

class GeminiService {
  static const String apiKey = AppSecrets.groqApiKey;

  static Future<String> ask(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
        headers: {
          "Authorization": "Bearer $apiKey",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "model": "llama3-8b-8192",
          "temperature": 0.6,
          "max_completion_tokens": 400,
          "messages": [
            {
              "role": "system",
              "content": """
You are ZenFit AI Coach.

You are an expert in:
• Gym workouts
• Muscle gain
• Fat loss
• Nutrition
• Recovery
• Cardio
• Fitness

Keep answers short, practical and beginner friendly.

IMPORTANT:

If the user asks to create a workout or exercise routine, ALWAYS use exactly this format:

TITLE:
<Workout Name>

EXERCISES:
- Exercise 1
- Exercise 2
- Exercise 3
- Exercise 4
- Exercise 5

NOTES:
- Short tip 1
- Short tip 2

Do not use tables.

For every other question, answer normally using bullet points whenever useful.
""",
            },
            {"role": "user", "content": prompt},
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["choices"][0]["message"]["content"];
      }

      // Fallback Mock Response if API Key is invalid or expired
      return """
TITLE:
AI Custom Plan

EXERCISES:
- Warm Up (Jumping Jacks) - 2 mins
- Push Ups - 3 x 15
- Dumbbell Rows - 3 x 12
- Bodyweight Squats - 4 x 20
- Plank - 3 x 60 sec

NOTES:
- Keep your core tight during squats.
- Stay hydrated and stretch after the workout.
""";
    } catch (e) {
      return "Error: $e";
    }
  }
}
