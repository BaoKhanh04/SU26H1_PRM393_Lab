import 'dart:async';

import 'package:flutter/material.dart';

import '../models/question.dart';

class Exercise17 extends StatefulWidget {
  const Exercise17({super.key});

  @override
  State<Exercise17> createState() => _Exercise17State();
}

class _Exercise17State extends State<Exercise17> {
  final List<Question> questions = [
    Question('2 + 2 = ?', '4'),
    Question('Capital of Vietnam?', 'Hanoi'),
    Question('What is Dart?', 'A programming language'),
  ];
  StreamSubscription<Question>? _subscription;
  String question = '';
  String answer = '';
  String category = 'Quiz';

  @override
  void initState() {
    super.initState();
    _startQuiz();
  }

  void _startQuiz() {
    _subscription = Stream.periodic(
      const Duration(seconds: 2),
      (count) => questions[count],
    ).take(questions.length).listen(
      (q) {
        String label;
        switch (q.question) {
          case '2 + 2 = ?':
            label = 'Math';
            break;
          case 'Capital of Vietnam?':
            label = 'Geography';
            break;
          case 'What is Dart?':
            label = 'Technology';
            break;
          default:
            label = 'Quiz';
        }

        setState(() {
          question = q.question;
          answer = q.answer;
          category = label;
        });
      },
      onDone: () {
        setState(() {
          question = 'Quiz completed';
          answer = 'Thanks for participating';
          category = 'Completed';
        });
        _subscription?.cancel();
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 17"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Category: $category', style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 16),
            Text(question, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(answer, style: const TextStyle(fontSize: 26)),
          ],
        ),
      ),
    );
  }
}
