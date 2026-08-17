import 'package:google_generative_ai/google_generative_ai.dart'; // Ensure you have this import
import 'package:firebase_remote_config/firebase_remote_config.dart';
import '../../env/secrets.dart';

class AIService {
  Future<String> getMoodInsights(String history) async {
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      final String modelName = remoteConfig.getString('model_name');

      // Use the standard constructor directly
      final model = GenerativeModel(
        model: modelName,
        apiKey: AppSecrets.geminiApiKey,
      );

      final response = await model.generateContent([
        Content.text("Analyze this mood history: $history. Provide brief, actionable advice.")
      ]);

      return response.text ?? "No response received.";
    } catch (e) {
      return "Connection error: $e";
    }
  }
}
