// ============================================================
// File: custom_text_field.dart
// Mô tả: TextField dùng chung cho mọi form trong ứng dụng.
//
// Toàn bộ style (border, padding, colors) được kế thừa từ theme
// InputDecorationTheme. Widget này chỉ cần bọc TextFormField và
// truyền các tham số đặc thù (controller, validator, onChanged).
// ============================================================

import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  /// controller: controller cho TextField.
  final TextEditingController controller;

  /// label: nhãn hiển thị phía trên (Material Design).
  final String label;

  /// hintText: gợi ý khi TextField rỗng.
  final String? hintText;

  /// obscureText: ẩn text (cho mật khẩu).
  final bool obscureText;

  /// keyboardType: loại bàn phím (text, email, number, ...).
  final TextInputType keyboardType;

  /// icon: icon bên trái.
  final IconData? icon;

  /// suffixIcon: icon bên phải (override theme default).
  final Widget? suffixIcon;

  /// maxLines: số dòng tối đa.
  final int maxLines;

  /// validator: hàm validate. Trả về null nếu hợp lệ, ngược lại trả về message lỗi.
  final String? Function(String?)? validator;

  /// onChanged: callback mỗi lần text đổi (search realtime).
  final ValueChanged<String>? onChanged;

  /// textInputAction: action của bàn phím (next, done, ...).
  final TextInputAction? textInputAction;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.icon,
    this.suffixIcon,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: obscureText ? 1 : maxLines,
      validator: validator,
      onChanged: onChanged,
      textInputAction: textInputAction,
      style: const TextStyle(
        fontSize: 15,
        color: Color(0xFF222222),
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: icon != null ? Icon(icon) : null,
        suffixIcon: suffixIcon,
      ),
    );
  }
}