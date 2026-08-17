import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'firestore_service.dart';
import 'mood_entry.dart';
import 'chat_widget.dart';
import 'package:firebase_core/firebase_core.dart';
// firebase_options removed


import 'package:firebase_remote_config/firebase_remote_config.dart';
import '../../../theme/colors.dart';

class MoodChart extends StatelessWidget {
  final FirestoreService _service = FirestoreService();
  MoodChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kBgColor,
        elevation: 0,
        title: const Text('Mental State', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<List<MoodEntry>>(
        stream: _service.getMoodEntries(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.white)));
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Log your first mood!", style: TextStyle(color: Colors.white)));
          }
          final data = snapshot.data!..sort((a, b) => a.date.compareTo(b.date));
          return Column(
            children: [
              Container(height: 200, padding: const EdgeInsets.all(16), child: LineChart(LineChartData(
                minY: 1, maxY: 5,
                titlesData: const FlTitlesData(
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [LineChartBarData(
                  spots: data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.score)).toList(),
                  isCurved: true, color: kAccent, barWidth: 4, dotData: const FlDotData(show: true),
                )],
              ))),
              AIChatWidget(moodHistory: "User logged moods: ${data.map((e) => e.score).toList()}"),
              Expanded(child: ListView.builder(
                itemCount: data.length, reverse: true,
                itemBuilder: (c, i) => ListTile(
                  leading: const Icon(Icons.mood, color: kAccent),
                  title: Text("Mood: ${data[i].score.toInt()}", style: const TextStyle(color: Colors.white)),
                  subtitle: Text(DateFormat.yMMMd().add_jm().format(data[i].date), style: const TextStyle(color: Colors.grey)),
                ),
              )),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
  backgroundColor: kAccent,
  onPressed: () {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        backgroundColor: kCardColor,
        title: const Text("How are you feeling? (1-5)", style: TextStyle(color: Colors.white)),
        children: List.generate(5, (index) => SimpleDialogOption(
          onPressed: () async {
            await _service.addMoodEntry(MoodEntry(score: (index + 1).toDouble(), date: DateTime.now()));
            if(context.mounted) Navigator.pop(context);
          },
          child: Text("Mood: ${index + 1}", style: const TextStyle(color: Colors.white)),
        )),
      ),
    );
  },
  child: const Icon(Icons.add, color: Colors.black),
),

    );
  }
}
