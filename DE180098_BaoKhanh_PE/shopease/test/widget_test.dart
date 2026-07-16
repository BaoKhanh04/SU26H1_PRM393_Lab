// ============================================================
// File: widget_test.dart
// Mô tả: Test cơ bản cho ứng dụng ShopEase.
// File này kiểm tra widget MyApp được build thành công.
// ============================================================

import 'package:flutter_test/flutter_test.dart';

import 'package:shopease/main.dart';

void main() {
  testWidgets('MyApp builds without errors', (WidgetTester tester) async {
    // Test chỉ kiểm tra việc build widget.
    // Lưu ý: trong môi trường test, Firebase chưa được khởi tạo,
    // nên test này chỉ mang tính chất smoke test ban đầu.
    await tester.pumpWidget(const MyApp());
  });
}