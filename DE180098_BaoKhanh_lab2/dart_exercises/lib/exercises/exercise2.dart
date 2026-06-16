import 'package:flutter/material.dart';

class Exercise2 extends StatelessWidget {
  const Exercise2({super.key});

  @override
  Widget build(BuildContext context) {

    int a = 12;
    int b = 5;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 2"),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Text("Addition: ${a + b}"),
            Text("Subtraction: ${a - b}"),
            Text("Multiplication: ${a * b}"),
            Text("Division: ${a / b}"),
            Text("Modulus: ${a % b}"),
          ],
        ),
      ),
    );
  }
}