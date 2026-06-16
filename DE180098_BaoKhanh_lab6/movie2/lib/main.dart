import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'main_shell.dart';

void main() {
  runApp(const CineScopeApp());
}

class CineScopeApp extends StatefulWidget {
  const CineScopeApp({super.key});

  @override
  State<CineScopeApp> createState() => _CineScopeAppState();
}

class _CineScopeAppState extends State<CineScopeApp> {
  bool _isDarkMode = true;

  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineScope',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: MainShell(
        onToggleTheme: _toggleTheme,
        isDarkMode: _isDarkMode,
      ),
    );
  }
}
