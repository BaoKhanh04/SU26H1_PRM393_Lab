import 'package:flutter/material.dart';

class Exercise4 extends StatelessWidget {
  const Exercise4({super.key});

  @override
  Widget build(BuildContext context) {

    int score = 82;
    String result;

    if (score < 50) {
      result = "Fail";
    } else if (score <= 65) {
      result = "Average";
    } else if (score <= 80) {
      result = "Good";
    } else {
      result = "Excellent";
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 4"),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Score: $score", style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 16),
            Text(result, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}