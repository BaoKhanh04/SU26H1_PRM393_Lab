/// main.dart — Entry point khởi tạo app và quản lý theme.
import 'package:flutter/material.dart';
import 'package:todo_app/core/theme/app_theme.dart';
import 'package:todo_app/screens/auth_wrapper.dart';
import 'package:todo_app/services/location_service.dart';

/// Khởi động app: xin quyền GPS sớm rồi chạy MyApp.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _requestLocationPermission();
  runApp(const MyApp());
}

/// Xin quyền truy cập vị trí (non-blocking, best-effort).
Future<void> _requestLocationPermission() async {
  try {
    await LocationService.instance.requestPermissionProactively();
  } catch (_) {}
}

/// Root widget quản lý ThemeMode cho toàn app.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Task Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: AuthWrapper(
        themeMode: _themeMode,
        onThemeToggle: _toggleTheme,
        onThemeSet: _setThemeMode,
      ),
    );
  }
}