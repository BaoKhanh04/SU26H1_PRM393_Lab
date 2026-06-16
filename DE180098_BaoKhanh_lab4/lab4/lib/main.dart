import 'package:flutter/material.dart';
import 'exercise1.dart';
import 'exercise2.dart';
import 'exercise3.dart';
import 'exercise4.dart';
import 'exercise5.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 4 Exercises',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Exercise 1',
        'subtitle': 'Basic Input Screen',
        'desc': 'Enter username and submit with clean notification popup.',
        'icon': Icons.input_rounded,
        'color': Colors.blue[600],
        'screen': const Exercise1Screen(),
      },
      {
        'title': 'Exercise 2',
        'subtitle': 'Basic ListView',
        'desc': 'Interactive list displaying styled containers with tap feedback.',
        'icon': Icons.list_rounded,
        'color': Colors.teal[600],
        'screen': const Exercise2Screen(),
      },
      {
        'title': 'Exercise 3',
        'subtitle': 'Getting Started Testing',
        'desc': 'Manage list items, toggle favorites, sort elements, and add items.',
        'icon': Icons.tune_rounded,
        'color': Colors.purple[600],
        'screen': const Exercise3Screen(),
      },
      {
        'title': 'Exercise 4',
        'subtitle': 'Group List View Demo',
        'desc': 'Grouped list representing Teams with custom colorful CircleAvatars.',
        'icon': Icons.group_work_rounded,
        'color': Colors.orange[700],
        'screen': const Exercise4Screen(),
      },
      {
        'title': 'Exercise 5',
        'subtitle': 'Validated Login Form',
        'desc': 'Welcome Back login form featuring inline validator errors and illustration.',
        'icon': Icons.lock_outline_rounded,
        'color': Colors.red[600],
        'screen': const Exercise5Screen(),
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lab 4 Assignment',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text(
              'DE180098 - Bao Khanh',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        centerTitle: false,
        elevation: 2,
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: menuItems.length,
          itemBuilder: (context, index) {
            final item = menuItems[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 16.0),
              child: Card(
                elevation: 2,
                color: Colors.white,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => item['screen']),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: item['color']!.withOpacity(0.12),
                          child: Icon(
                            item['icon'],
                            color: item['color'],
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'],
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: item['color'],
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item['subtitle'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item['desc'],
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: Colors.grey[600],
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Align(
                          alignment: Alignment.center,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 18.0),
                            child: Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.grey[400],
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
