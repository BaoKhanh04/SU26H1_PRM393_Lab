import 'package:flutter/material.dart';

class Person {

  String info() {
    return "I am Person";
  }
}

class Employee extends Person {

  @override
  String info() {
    return "I am Employee";
  }
}

class Exercise13 extends StatelessWidget {
  const Exercise13({super.key});

  @override
  Widget build(BuildContext context) {

    Employee emp = Employee();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 13"),
      ),

      body: Center(
        child: Text(
          emp.info(),
          style: const TextStyle(fontSize: 40),
        ),
      ),
    );
  }
}