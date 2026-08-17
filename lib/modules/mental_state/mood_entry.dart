class MoodEntry {
  final DateTime date;
  final double score;

  MoodEntry({required this.date, required this.score});

  // Converts the object to a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'score': score,
    };
  }

  // Creates an object from a Firestore Map
  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      date: DateTime.parse(map['date']),
      score: map['score'].toDouble(),
    );
  }
}
