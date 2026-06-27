import 'dart:async';
import 'package:flutter/material.dart';

/// Widget bộ đếm thời gian Pomodoro - công cụ quản lý thời gian làm việc hiệu quả
/// Chu kỳ Pomodoro gồm: 25 phút làm việc -> 5 phút nghỉ ngơi -> lặp lại
/// Người dùng có thể bắt đầu, tạm dừng và reset bộ đếm
class PomodoroTimer extends StatefulWidget {
  /// Callback được gọi khi một phiên làm việc hoàn thành
  final VoidCallback? onSessionComplete;
  /// Số phút cho phiên làm việc (mặc định 25 phút)
  final int workMinutes;
  /// Số phút cho phiên nghỉ ngơi (mặc định 5 phút)
  final int breakMinutes;

  const PomodoroTimer({
    super.key,
    this.onSessionComplete,
    this.workMinutes = 25,
    this.breakMinutes = 5,
  });

  @override
  State<PomodoroTimer> createState() => _PomodoroTimerState();
}

/// State của PomodoroTimer - quản lý timer, trạng thái và số phiên đã hoàn thành
class _PomodoroTimerState extends State<PomodoroTimer> {
  /// Số giây còn lại trong phiên hiện tại
  late int _remainingSeconds;
  /// Timer để đếm ngược
  Timer? _timer;
  /// Trạng thái timer đang chạy hay đang tạm dừng
  bool _isRunning = false;
  /// Cờ đánh dấu đang trong phiên nghỉ ngơi hay phiên làm việc
  bool _isBreak = false;
  /// Số phiên làm việc đã hoàn thành
  int _sessionsCompleted = 0;

  /// Khởi tạo state - đặt thời gian ban đầu là thời gian làm việc
  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.workMinutes * 60;
  }

  /// Hủy timer khi widget bị dispose để tránh memory leak
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Bắt đầu đếm ngược
  void _start() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _onPhaseComplete();
      }
    });
  }

  /// Tạm dừng bộ đếm
  void _pause() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  /// Reset bộ đếm về trạng thái ban đầu
  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isBreak = false;
      _remainingSeconds = widget.workMinutes * 60;
    });
  }

  /// Xử lý khi một phiên (làm việc hoặc nghỉ) hoàn thành
  void _onPhaseComplete() {
    _timer?.cancel();
    setState(() => _isRunning = false);

    /// Nếu là phiên làm việc, tăng số phiên đã hoàn thành
    if (!_isBreak) {
      _sessionsCompleted++;
      widget.onSessionComplete?.call();
    }

    /// Chuyển sang phiên tiếp theo (nghỉ -> làm việc, làm việc -> nghỉ)
    final isBreakNow = !_isBreak;
    setState(() {
      _isBreak = isBreakNow;
      _remainingSeconds = isBreakNow
          ? widget.breakMinutes * 60
          : widget.workMinutes * 60;
    });

    /// Hiển thị thông báo cho người dùng
    final message = isBreakNow ? 'Đến lúc nghỉ ngơi!' : 'Sẵn sàng tập trung?';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  /// Format thời gian hiển thị thành MM:SS
  String get _timeDisplay {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Tính tiến độ (0.0 - 1.0) cho progress indicator
  double get _progress {
    final total = _isBreak
        ? widget.breakMinutes * 60
        : widget.workMinutes * 60;
    return _remainingSeconds / total;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    /// Màu xanh cho phiên nghỉ, màu chủ đạo cho phiên làm việc
    final phaseColor = _isBreak ? const Color(0xFF2DC653) : primaryColor;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF1E3A3A) : const Color(0xFFCCFBF1),
        ),
      ),
      child: Column(
        children: [
          /// Header với tiêu đề và badge trạng thái
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bộ đếm Pomodoro',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: phaseColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isBreak ? 'Nghỉ ngơi' : 'Tập trung',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: phaseColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          /// Vòng tròn progress với thời gian ở giữa
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: _progress,
                  strokeWidth: 8,
                  backgroundColor: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFE0F2FE),
                  valueColor: AlwaysStoppedAnimation<Color>(phaseColor),
                ),
              ),
              Column(
                children: [
                  /// Hiển thị thời gian còn lại
                  Text(
                    _timeDisplay,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  /// Số phiên hiện tại
                  Text(
                    'Phiên ${_sessionsCompleted + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          /// Các nút điều khiển: Reset, Start/Pause
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// Nút Reset
              IconButton(
                onPressed: _reset,
                icon: Icon(
                  Icons.refresh,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
                style: IconButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFF0FDF9),
                ),
              ),
              const SizedBox(width: 12),

              /// Nút Bắt đầu/Tạm dừng
              ElevatedButton.icon(
                onPressed: _isRunning ? _pause : _start,
                icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow, size: 22),
                label: Text(_isRunning ? 'Tạm dừng' : 'Bắt đầu'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: phaseColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          /// Hiển thị số phiên đã hoàn thành
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.local_fire_department,
                size: 16,
                color: const Color(0xFFFF6B6B),
              ),
              const SizedBox(width: 4),
              Text(
                'Đã hoàn thành $_sessionsCompleted phiên',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
