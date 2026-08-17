import 'package:cloud_firestore/cloud_firestore.dart';
import 'mood_entry.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // This function pushes your data to the 'mood_entries' collection
  Future<void> addMoodEntry(MoodEntry entry) async {
    try {
      await _db.collection('mood_entries').add(entry.toMap());
      print("Successfully added to Firestore!");
    } catch (e) {
      print("Error adding to Firestore: $e");
    }
  }

  // Use this function to fetch your mood entries from Firestore
  Stream<List<MoodEntry>> getMoodEntries() {
    return _db.collection('mood_entries').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => MoodEntry.fromMap(doc.data())).toList();
    });
  }
}
