import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Add this to your pubspec.yaml
import 'firestore_service.dart';
import 'mood_entry.dart';

class MoodChart extends StatelessWidget {
  final FirestoreService _firestoreService = FirestoreService();

  MoodChart({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<MoodEntry>>(
      stream: _firestoreService.getMoodEntries(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No mood entries yet. Log your first!"));
        }

        final moodData = snapshot.data!;
        // Sort data by date
        moodData.sort((a, b) => a.date.compareTo(b.date));

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: CustomPaint(painter: MyChartPainter(data: moodData)),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: moodData.length,
                itemBuilder: (context, index) {
                  final entry = moodData[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text(entry.score.toInt().toString())),
                    title: Text("Mood Level: ${entry.score.toStringAsFixed(1)}"),
                    subtitle: Text(DateFormat('MMM d, h:mm a').format(entry.date)),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class MyChartPainter extends CustomPainter {
  final List<MoodEntry> data;
  MyChartPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    // Dynamic color: Green for high (4-5), Orange for mid (3), Red for low (1-2)
    final double avgScore = data.map((e) => e.score).reduce((a, b) => a + b) / data.length;
    final Color lineColor = avgScore >= 4 ? Colors.green : (avgScore >= 3 ? Colors.orange : Colors.red);

    final paintLine = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    double dx = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      double x = i * dx;
      double y = size.height - ((data[i].score - 1) / 4 * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paintLine);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
