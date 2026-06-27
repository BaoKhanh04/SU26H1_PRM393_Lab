import 'package:flutter/material.dart';
import 'package:todo_app/services/auth_service.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/widgets/app_button.dart';
import 'package:todo_app/widgets/app_card.dart';
import 'package:todo_app/widgets/app_text_field.dart';

/// Màn hình đăng nhập và đăng ký tài khoản của ứng dụng.
class LoginScreen extends StatefulWidget {
  /// Callback khi đăng nhập hoặc đăng ký tài khoản thành công.
  final VoidCallback onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameOrEmailCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;

  @override
  void dispose() {
    _usernameOrEmailCtrl.dispose();
    _emailCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  /// Thực hiện đăng nhập hoặc đăng ký tài khoản khi người dùng nhấn nút submit.
  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _loading = true);

    try {
      if (_isLogin) {
        final success = await AuthService.login(
          _usernameOrEmailCtrl.text.trim(),
          _passwordCtrl.text.trim(),
        );
        
        if (success) {
          widget.onLoginSuccess();
        } else {
          _showError('Invalid username/email or password');
        }
      } else {
        final result = await AuthService.register(
          _usernameCtrl.text.trim(),
          _emailCtrl.text.trim(),
          _passwordCtrl.text.trim(),
        );
        
        if (result.success) {
          widget.onLoginSuccess();
        } else {
          _showError(result.errorMessage ?? 'Sign up failed. Please try again.');
        }
      }
    } catch (e, st) {
      debugPrint('Auth error: $e');
      debugPrintStack(stackTrace: st);
      _showError('An error occurred. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Hiển thị thông báo lỗi lên giao diện bằng SnackBar.
  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: const Color(0xFFFF6B6B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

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
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDesignSystem.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDesignSystem.xl, 
                  vertical: AppDesignSystem.xxl
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(AppDesignSystem.lg),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.task_alt, size: 48, color: primaryColor),
                        ),
                      ),
                      const SizedBox(height: AppDesignSystem.lg),
                      Center(
                        child: Text(
                          _isLogin ? 'Welcome Back' : 'Create Account',
                          style: AppDesignSystem.headingLarge(context),
                        ),
                      ),
                      const SizedBox(height: AppDesignSystem.xs),
                      Center(
                        child: Text(
                          _isLogin 
                              ? 'Sign in to access your tasks' 
                              : 'Start organizing your day with AI',
                          style: AppDesignSystem.bodySecondary(context),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: AppDesignSystem.xxl),
                      if (_isLogin)
                        AppTextField(
                          key: const ValueKey('login_username_email'),
                          controller: _usernameOrEmailCtrl,
                          hintText: 'Username or Email',
                          labelText: 'Username or Email',
                          prefixIcon: Icon(
                            Icons.person_outline, 
                            color: AppDesignSystem.getTextColorSecondary(context), 
                            size: 20
                          ),
                          validator: (v) => v == null || v.trim().isEmpty 
                              ? 'Please enter username or email' 
                              : null,
                        )
                      else ...[
                        AppTextField(
                          key: const ValueKey('register_username'),
                          controller: _usernameCtrl,
                          hintText: 'Username',
                          labelText: 'Username',
                          prefixIcon: Icon(
                            Icons.person_outline, 
                            color: AppDesignSystem.getTextColorSecondary(context), 
                            size: 20
                          ),
                          validator: (v) => v == null || v.trim().length < 3 
                              ? 'Username must be at least 3 characters' 
                              : null,
                        ),
                        const SizedBox(height: AppDesignSystem.lg),
                        AppTextField(
                          key: const ValueKey('register_email'),
                          controller: _emailCtrl,
                          hintText: 'Email',
                          labelText: 'Email',
                          prefixIcon: Icon(
                            Icons.mail_outline, 
                            color: AppDesignSystem.getTextColorSecondary(context), 
                            size: 20
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Please enter email';
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: AppDesignSystem.lg),
                      AppTextField(
                        key: const ValueKey('auth_password'),
                        controller: _passwordCtrl,
                        obscureText: true,
                        hintText: 'Password',
                        labelText: 'Password',
                        prefixIcon: Icon(
                          Icons.lock_outline, 
                          color: AppDesignSystem.getTextColorSecondary(context), 
                          size: 20
                        ),
                        validator: (v) => v == null || v.trim().length < 6 
                            ? 'Password must be at least 6 characters' 
                            : null,
                      ),
                      const SizedBox(height: AppDesignSystem.xxl),
                      AppButton(
                        onPressed: _loading ? null : _submit,
                        text: _isLogin ? 'Sign In' : 'Sign Up',
                        isLoading: _loading,
                        style: AppButtonStyle.primary,
                      ),
                      const SizedBox(height: AppDesignSystem.lg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isLogin 
                                ? "Don't have an account? " 
                                : 'Already have an account? ',
                            style: AppDesignSystem.bodySecondary(context),
                          ),
                          GestureDetector(
                            onTap: () => setState(() {
                              _isLogin = !_isLogin;
                              _formKey.currentState?.reset();
                            }),
                            child: Text(
                              _isLogin ? 'Sign Up' : 'Sign In',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
