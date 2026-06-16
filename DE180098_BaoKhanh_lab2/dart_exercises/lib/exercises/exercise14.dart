import 'package:flutter/material.dart';

Future<List<int>> loadData() async {
  await Future.delayed(const Duration(seconds: 2));
  return [10, 20, 30, 40, 50];
}

class Exercise14 extends StatefulWidget {
  const Exercise14({super.key});

  @override
  State<Exercise14> createState() => _Exercise14State();
}

class _Exercise14State extends State<Exercise14> {
  List<int>? data;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    data = await loadData();
    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 14"),
      ),
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : Text(
                "Loaded: ${data.toString()}",
                style: const TextStyle(fontSize: 30),
              ),
      ),
    );
  }
}
