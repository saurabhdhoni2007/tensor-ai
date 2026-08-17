import 'package:flutter/material.dart';

class CalendarRow extends StatelessWidget {
  const CalendarRow({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 65,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: const [
          DayCard(day: "Mon", date: "01", selected: false),
          DayCard(day: "Tue", date: "02", selected: false),
          DayCard(day: "Wed", date: "03", selected: true),
          DayCard(day: "Thu", date: "04", selected: false),
          DayCard(day: "Fri", date: "05", selected: false),
          DayCard(day: "Sat", date: "06", selected: false),
          DayCard(day: "Sun", date: "07", selected: false),
        ],
      ),
    );
  }
}

class DayCard extends StatelessWidget {
  final String day;
  final String date;
  final bool selected;

  const DayCard({
    super.key,
    required this.day,
    required this.date,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFC8F135) : const Color(0xFF151515),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day,
            style: TextStyle(
              color: selected ? Colors.black : Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: TextStyle(
              color: selected ? Colors.black : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
