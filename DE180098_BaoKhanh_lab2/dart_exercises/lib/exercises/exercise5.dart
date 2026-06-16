import 'package:flutter/material.dart';

class Exercise5 extends StatelessWidget {
  const Exercise5({super.key});

  @override
  Widget build(BuildContext context) {

    String day = "Wed";
    String activity;

    switch (day) {
      case "Mon":
        activity = "Attend Dart class";
        break;
      case "Tue":
        activity = "Practice exercises";
        break;
      case "Wed":
        activity = "Review assignments";
        break;
      case "Thu":
        activity = "Work on project";
        break;
      case "Fri":
        activity = "Team discussion";
        break;
      case "Sat":
        activity = "Rest and read";
        break;
      case "Sun":
        activity = "Plan next week";
        break;
      default:
        activity = "No activity assigned";
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 5"),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Day: $day", style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 14),
            Text(activity, style: const TextStyle(fontSize: 32)),
          ],
        ),
      ),
    );
  }
}