import 'package:flutter/material.dart';

import '../models/student.dart';

class Exercise11 extends StatelessWidget {
  const Exercise11({super.key});

  @override
  Widget build(BuildContext context) {

    List<Student> students = [

      Student("A", 20, 3.2),
      Student("B", 21, 3.5),
      Student("C", 19, 3.8),
      Student("D", 22, 3.1),
      Student("E", 20, 3.9),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 11"),
      ),

      body: ListView.builder(

        itemCount: students.length,

        itemBuilder: (context, index) {

          Student s = students[index];

          return Card(
            margin: const EdgeInsets.all(10),

            child: ListTile(

              title: Text(s.name),

              subtitle: Text(
                "Age: ${s.age} | GPA: ${s.gpa}",
              ),
            ),
          );
        },
      ),
    );
  }
}