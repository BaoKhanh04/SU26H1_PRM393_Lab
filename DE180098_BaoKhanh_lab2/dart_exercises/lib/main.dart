import 'package:flutter/material.dart';

import 'exercises/exercise1.dart';
import 'exercises/exercise2.dart';
import 'exercises/exercise3.dart';
import 'exercises/exercise4.dart';
import 'exercises/exercise5.dart';
import 'exercises/exercise6.dart';
import 'exercises/exercise7.dart';
import 'exercises/exercise8.dart';
import 'exercises/exercise9.dart';
import 'exercises/exercise10.dart';
import 'exercises/exercise11.dart';
import 'exercises/exercise12.dart';
import 'exercises/exercise13.dart';
import 'exercises/exercise14.dart';
import 'exercises/exercise15.dart';
import 'exercises/exercise16.dart';
import 'exercises/exercise17.dart';

void main() {
  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dart Exercises"),
      ),

      body: ListView(
        children: [

          buildButton(
            context,
            "Exercise 1",
            const Exercise1(),
          ),

          buildButton(
            context,
            "Exercise 2",
            const Exercise2(),
          ),

          buildButton(
            context,
            "Exercise 3",
            const Exercise3(),
          ),

          buildButton(
            context,
            "Exercise 4",
            const Exercise4(),
          ),

          buildButton(
            context,
            "Exercise 5",
            const Exercise5(),
          ),

          buildButton(
            context,
            "Exercise 6",
            const Exercise6(),
          ),

          buildButton(
            context,
            "Exercise 7",
            const Exercise7(),
          ),

          buildButton(
            context,
            "Exercise 8",
            const Exercise8(),
          ),

          buildButton(
            context,
            "Exercise 9",
            const Exercise9(),
          ),

          buildButton(
            context,
            "Exercise 10",
            const Exercise10(),
          ),

          buildButton(
            context,
            "Exercise 11",
            const Exercise11(),
          ),

          buildButton(
            context,
            "Exercise 12",
            const Exercise12(),
          ),

          buildButton(
            context,
            "Exercise 13",
            const Exercise13(),
          ),

          buildButton(
            context,
            "Exercise 14",
            const Exercise14(),
          ),

          buildButton(
            context,
            "Exercise 15",
            const Exercise15(),
          ),

          buildButton(
            context,
            "Exercise 16",
            const Exercise16(),
          ),

          buildButton(
            context,
            "Exercise 17",
            const Exercise17(),
          ),
        ],
      ),
    );
  }

  Widget buildButton(
    BuildContext context,
    String title,
    Widget page,
  ) {
    return Padding(
      padding: const EdgeInsets.all(10),

      child: ElevatedButton(
        onPressed: () {

          Navigator.push(
            context,

            MaterialPageRoute(
              builder: (_) => page,
            ),
          );
        },

        child: Text(title),
      ),
    );
  }
}