import 'package:flutter/material.dart';

/// Widget công tắc chủ đề có hoạt ảnh - cho phép người dùng chuyển đổi giữa chế độ sáng và tối
/// Widget sử dụng animation để tạo hiệu ứng trượt mượt mà khi chuyển đổi
/// Icon mặt trời (chế độ sáng) và mặt trăng (chế độ tối) được hiển thị với độ mờ thay đổi
class ThemeToggle extends StatefulWidget {
  /// Chế độ chủ đề hiện tại
  final ThemeMode themeMode;
  /// Callback được gọi khi người dùng nhấn công tắc
  final VoidCallback onToggle;

  const ThemeToggle({
    super.key,
    required this.themeMode,
    required this.onToggle,
  });

  @override
  State<ThemeToggle> createState() => _ThemeToggleState();
}

/// State của ThemeToggle - quản lý animation cho hiệu ứng chuyển đổi
class _ThemeToggleState extends State<ThemeToggle>
    with SingleTickerProviderStateMixin {
  /// Animation controller để điều khiển animation
  late AnimationController _controller;
  /// Animation với curve easing
  late Animation<double> _animation;

  /// Khởi tạo animation controller
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    /// Nếu đang ở chế độ tối, bắt đầu animation ở vị trí kết thúc (đã bật)
    if (widget.themeMode == ThemeMode.dark) {
      _controller.value = 1.0;
    }
  }

  /// Cập nhật animation khi themeMode thay đổi từ bên ngoài
  @override
  void didUpdateWidget(ThemeToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.themeMode == ThemeMode.dark) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  /// Hủy animation controller khi widget bị dispose
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    /// Màu accent cho icon đang hoạt động
    final activeColor = const Color(0xFF0D9488);

    return GestureDetector(
      onTap: widget.onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E293B)
              : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isDark
                ? const Color(0xFF334155)
                : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Icon mặt trời - hiển thị rõ khi ở chế độ sáng
            _buildIcon(
              Icons.light_mode,
              activeColor,
              _animation.value == 0,
            ),

            /// Thanh trượt với vòng tròn di chuyển
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 28,
                  height: 20,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    children: [
                      /// Vòng tròn di chuyển từ trái sang phải dựa trên giá trị animation
                      Positioned(
                        left: _animation.value * 12,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: activeColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            /// Icon mặt trăng - hiển thị rõ khi ở chế độ tối
            _buildIcon(
              Icons.dark_mode,
              const Color(0xFF5EEAD4),
              _animation.value == 1,
            ),
          ],
        ),
      ),
    );
  }

  /// Tạo icon với animation mờ
  /// [icon] - IconData của icon cần hiển thị
  /// [color] - Màu sắc của icon
  /// [isActive] - Icon có đang hoạt động (hiển thị rõ) hay không
  Widget _buildIcon(IconData icon, Color color, bool isActive) {
    return AnimatedOpacity(
      opacity: isActive ? 1.0 : 0.4,
      duration: const Duration(milliseconds: 200),
      child: Icon(icon, size: 18, color: color),
    );
  }
}
