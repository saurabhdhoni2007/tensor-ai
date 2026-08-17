class OverloadService {
  static List<String> calculateOverload(List<String> exercises) {
    return exercises.map((ex) {
      if (ex.contains(" - ")) {
        final parts = ex.split(" - ");
        final name = parts[0];
        final repScheme = parts[1];
        
        // Mock progressive overload logic
        if (name.contains("Press") || name.contains("Squat") || name.contains("Deadlift")) {
          return "$name - $repScheme\n(AI: Try +2.5kg today)";
        } else {
          return "$name - $repScheme\n(AI: Try +1 extra rep today)";
        }
      }
      return ex;
    }).toList();
  }
}
