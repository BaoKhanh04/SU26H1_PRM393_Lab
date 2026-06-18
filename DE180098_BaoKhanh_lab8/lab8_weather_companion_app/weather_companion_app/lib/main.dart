import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WeatherCompanionApp());
}

class WeatherCompanionApp extends StatefulWidget {
  const WeatherCompanionApp({super.key});

  @override
  State<WeatherCompanionApp> createState() => _WeatherCompanionAppState();
}

class _WeatherCompanionAppState extends State<WeatherCompanionApp> {
  final StorageService _storageService = StorageService();
  bool _isDarkMode = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final isDark = await _storageService.isDarkMode();
    setState(() {
      _isDarkMode = isDark;
      _isLoading = false;
    });
  }

  Future<void> _toggleTheme() async {
    final newValue = !_isDarkMode;
    await _storageService.setDarkMode(newValue);
    setState(() {
      _isDarkMode = newValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Weather Companion Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(
        onThemeToggle: _toggleTheme,
        isDarkMode: _isDarkMode,
      ),
    );
  }
}
