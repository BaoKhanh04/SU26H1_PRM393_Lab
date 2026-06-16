import 'package:flutter/material.dart';

class Exercise3 extends StatelessWidget {
  const Exercise3({super.key});

  @override
  Widget build(BuildContext context) {

    var name = "Hoang Vo Bao Khanh"; // var infers String automatically

    dynamic detail = 22; // dynamic can hold any type
    detail = "Age: 22";

    final school = "FPT University"; // final can be set once at runtime

    const pi = 3.14; // const is a compile-time constant

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 3"),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Text("var name = $name", style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 10),
            Text("dynamic detail = $detail", style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 10),
            Text("final school = $school", style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 10),
            Text("const pi = $pi", style: const TextStyle(fontSize: 22)),
          ],
        ),
      ),
    );
  }
}