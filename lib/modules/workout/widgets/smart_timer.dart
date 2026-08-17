import 'package:flutter/material.dart';
import 'dart:async';
import '../../../theme/colors.dart';

class SmartTimer extends StatefulWidget {
  final int initialSeconds;
  
  const SmartTimer({super.key, this.initialSeconds = 90});

  @override
  State<SmartTimer> createState() => _SmartTimerState();
}

class _SmartTimerState extends State<SmartTimer> {
  late int secondsRemaining;
  Timer? timer;
  bool isRunning = false;

  @override
  void initState() {
    super.initState();
    secondsRemaining = widget.initialSeconds;
  }

  void toggleTimer() {
    if (isRunning) {
      timer?.cancel();
    } else {
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (secondsRemaining > 0) {
          setState(() => secondsRemaining--);
        } else {
          t.cancel();
          setState(() => isRunning = false);
        }
      });
    }
    setState(() => isRunning = !isRunning);
  }
  
  void resetTimer(int seconds) {
    timer?.cancel();
    setState(() {
      secondsRemaining = seconds;
      isRunning = false;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String minutesStr = (secondsRemaining ~/ 60).toString().padLeft(2, '0');
    String secondsStr = (secondsRemaining % 60).toString().padLeft(2, '0');
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isRunning ? kAccent : Colors.transparent, width: 2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.timer_rounded, color: kAccent),
                  SizedBox(width: 8),
                  Text("AI Rest Timer", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              Text("$minutesStr:$secondsStr", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildPreset("Isolation", 60),
              _buildPreset("Hypertrophy", 90),
              _buildPreset("Strength", 180),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isRunning ? Colors.redAccent : kAccent,
                foregroundColor: Colors.black,
              ),
              onPressed: toggleTimer,
              child: Text(isRunning ? "PAUSE" : "START REST", style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
  
  Widget _buildPreset(String label, int seconds) {
    return GestureDetector(
      onTap: () => resetTimer(seconds),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: kCardColorLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ),
    );
  }
}
