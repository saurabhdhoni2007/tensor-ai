import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import 'dart:async';

class VisionCameraScreen extends StatefulWidget {
  const VisionCameraScreen({super.key});

  @override
  State<VisionCameraScreen> createState() => _VisionCameraScreenState();
}

class _VisionCameraScreenState extends State<VisionCameraScreen> {
  bool isScanning = true;
  String feedback = "Analyzing posture and angles...";

  @override
  void initState() {
    super.initState();
    // Simulate AI scanning
    Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() { feedback = "Keep your back straight! Lower your hips slightly."; isScanning = false; });
    });
    Timer(const Duration(seconds: 7), () {
      if (mounted) setState(() { feedback = "Perfect form! Excellent rep speed."; });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Simulated Camera Feed
          Container(
            color: const Color(0xFF0F0F0F),
            child: Center(
              child: Icon(Icons.videocam_rounded, color: Colors.white.withValues(alpha: 0.1), size: 100),
            )
          ),
          
          // Bounding box overlay
          Center(
            child: Container(
              width: 320,
              height: 480,
              decoration: BoxDecoration(
                border: Border.all(color: kAccent.withValues(alpha: 0.6), width: 3),
                borderRadius: BorderRadius.circular(24),
              ),
              child: isScanning 
                ? const Center(child: CircularProgressIndicator(color: kAccent))
                : const Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Text("98% AI Match", style: TextStyle(color: kAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
            ),
          ),

          // Top Header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  const Text("Tensor Vision AI", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),

          // Bottom Feedback Panel
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: kAccent.withValues(alpha: 0.15), blurRadius: 20, spreadRadius: 2)
                ]
              ),
              child: Row(
                children: [
                  const Icon(Icons.psychology, color: kAccent, size: 32),
                  const SizedBox(width: 16),
                  Expanded(child: Text(feedback, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
