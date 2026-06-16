import 'package:flutter/material.dart';

double calcSalary(
  double hours,
  double rate,
) =>
    hours * rate;

class Exercise6 extends StatelessWidget {
  const Exercise6({super.key});

  @override
  Widget build(BuildContext context) {

    double salary =
    calcSalary(8, 15);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 6"),
      ),

      body: Center(
        child: Text(
          "Salary: $salary",
          style: const TextStyle(fontSize: 35),
        ),
      ),
    );
  }
}