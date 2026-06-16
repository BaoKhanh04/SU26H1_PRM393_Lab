import 'package:flutter/material.dart';

class Exercise1 extends StatelessWidget {
  const Exercise1({super.key});

  @override
  Widget build(BuildContext context) {

    String name = "Hoang Vo Bao Khanh";
    int age = 22;
    double gpa = 7.6;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 1"),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Text(
              "Student name: $name",
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(height: 12),
            Text(
              "Age: $age",
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(height: 12),
            Text(
              "GPA: $gpa",
              style: const TextStyle(fontSize: 28),
            ),
          ],
        ),
      ),
    );
  }
}