import 'package:flutter/material.dart';

class Exercise8 extends StatelessWidget {
  const Exercise8({super.key});

  @override
  Widget build(BuildContext context) {

    List<int> numbers = [
      1,2,3,4,5,6,7,8,9,10
    ];

    List<int> even = [];
    List<int> odd = [];

    for (int n in numbers) {

      if (n % 2 == 0) {
        even.add(n);
      }
      else {
        odd.add(n);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 8"),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Text("Even: $even"),

            const SizedBox(height: 20),

            Text("Odd: $odd"),
          ],
        ),
      ),
    );
  }
}