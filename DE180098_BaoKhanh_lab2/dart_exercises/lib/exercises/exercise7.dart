import 'package:flutter/material.dart';

List<String> registrationLogs = [];

void register({
  required String name,
  int age = 18,
}) {
  registrationLogs.add("Name: $name | Age: $age");
}

class Exercise7 extends StatelessWidget {
  const Exercise7({super.key});

  @override
  Widget build(BuildContext context) {
    registrationLogs.clear();
    register(name: "Hoang Vo Bao Khanh");
    register(name: "Minh", age: 24);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 7"),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            for (final log in registrationLogs)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(log, style: const TextStyle(fontSize: 22)),
              ),
          ],
        ),
      ),
    );
  }
}