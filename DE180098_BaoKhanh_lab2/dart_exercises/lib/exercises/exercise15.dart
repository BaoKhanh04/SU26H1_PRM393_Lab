import 'dart:async';

import 'package:flutter/material.dart';

class Exercise15 extends StatefulWidget {
  const Exercise15({super.key});

  @override
  State<Exercise15> createState() => _Exercise15State();
}

class _Exercise15State extends State<Exercise15> {
  List<int> numbers = [];
  StreamSubscription<int>? _subscription;
  bool completed = false;

  @override
  void initState() {
    super.initState();
    startStream();
  }

  void startStream() {
    _subscription = Stream.periodic(
      const Duration(seconds: 1),
      (count) => count + 1,
    ).take(5).listen(
      (data) {
        setState(() {
          numbers.add(data);
        });
      },
      onDone: () {
        setState(() {
          completed = true;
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
        title: const Text("Exercise 15"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              numbers.isEmpty ? 'Waiting for stream...' : numbers.toString(),
              style: const TextStyle(fontSize: 32),
            ),
            const SizedBox(height: 20),
            Text(
              completed ? 'Stream completed and canceled' : 'Listening...',
              style: const TextStyle(fontSize: 22),
            ),
          ],
        ),
      ),
    );
  }
}
