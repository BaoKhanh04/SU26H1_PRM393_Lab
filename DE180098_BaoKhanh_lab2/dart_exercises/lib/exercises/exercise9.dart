import 'package:flutter/material.dart';

class Exercise9 extends StatelessWidget {
  const Exercise9({super.key});

  @override
  Widget build(BuildContext context) {

    Set<String> courses = {
      "Flutter",
      "Java",
      "React",
    };

    courses.add("Flutter");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 9"),
      ),

      body: Center(
        child: Text(
          courses.toString(),
          style: const TextStyle(fontSize: 30),
        ),
      ),
    );
  }
}