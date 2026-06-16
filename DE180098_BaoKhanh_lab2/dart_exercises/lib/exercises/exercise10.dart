import 'package:flutter/material.dart';

class Exercise10 extends StatelessWidget {
  const Exercise10({super.key});

  @override
  Widget build(BuildContext context) {

    Map<String, int> scores = {
      "Khoa": 90,
      "An": 85,
      "Minh": 95,
    };

    String topStudent = "";
    int highest = 0;

    scores.forEach((name, score) {

      if (score > highest) {
        highest = score;
        topStudent = name;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 10"),
      ),

      body: Center(
        child: Text(
          "$topStudent : $highest",
          style: const TextStyle(fontSize: 35),
        ),
      ),
    );
  }
}