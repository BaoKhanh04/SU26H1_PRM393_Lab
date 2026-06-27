/// AuthWrapper — Router kiểm tra đăng nhập: HomeScreen nếu đã login, LoginScreen nếu chưa.
import 'package:flutter/material.dart';
import 'package:todo_app/services/auth_service.dart';
import 'package:todo_app/screens/home_screen.dart';
import 'package:todo_app/screens/login_screen.dart';

class AuthWrapper extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onThemeToggle;
  final void Function(ThemeMode) onThemeSet;

  const AuthWrapper({
    super.key,
    required this.themeMode,
    required this.onThemeToggle,
    required this.onThemeSet,
  });

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _loading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  /// Kiểm tra session, cập nhật state để render HomeScreen hoặc LoginScreen.
  Future<void> _checkStatus() async {
    final status = await AuthService.checkLoginStatus();
    if (mounted) {
      setState(() {
        _isLoggedIn = status;
        _loading = false;
      });
    }
  }

  void _onLoginSuccess() {
    setState(() {
      _isLoggedIn = true;
    });
  }

  void _onLogout() {
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                  : [const Color(0xFFF0FDF9), const Color(0xFFCCFBF1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (_isLoggedIn) {
      return HomeScreen(
        themeMode: widget.themeMode,
        onThemeToggle: widget.onThemeToggle,
        onThemeSet: widget.onThemeSet,
        onLogout: _onLogout,
      );
    }

    return LoginScreen(
      onLoginSuccess: _onLoginSuccess,
    );
  }
}