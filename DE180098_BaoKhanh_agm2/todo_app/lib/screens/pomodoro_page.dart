/// pomodoro_page.dart — Màn hình Pomodoro Timer.
///
/// Chức năng:
///
/// 1. **Timer**: đồng hồ đếm ngược Pomodoro (mặc định 25 phút).
///    - Đếm ngược từng giây
///    - Khi hết giờ → auto chuyển sang Break (5 phút)
///    - Sau 4 phiên Pomodoro → long break (15 phút)
///
/// 2. **Controls**: Start / Pause / Reset / Skip
///
/// 3. **Session counter**: hiển thị số phiên đã hoàn thành hôm nay.
///
/// Props (từ HomeScreen):
/// - `focusTime`: tổng phút focus của user (hiển thị thống kê)
/// - `onPomodoroComplete`: cập nhật focus time vào DB khi phiên kết thúc
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:todo_app/core/theme/app_design_system.dart';

/// Các chế độ timer.
///
/// - **pomodoro**: 25 phút focus
/// - **shortBreak**: 5 phút nghỉ ngắn
/// - **longBreak**: 15 phút nghỉ dài (sau 4 phiên pomodoro)
enum _TimerMode { pomodoro, shortBreak, longBreak }

/// Các config thời gian (phút).
const int _pomodoroDuration = 25;
const int _shortBreakDuration = 5;
const int _longBreakDuration = 15;
const int _sessionsBeforeLongBreak = 4;

/// Số giây cho mỗi mode.
int _totalSecondsForMode(_TimerMode mode) {
  switch (mode) {
    case _TimerMode.pomodoro:
      return _pomodoroDuration * 60;
    case _TimerMode.shortBreak:
      return _shortBreakDuration * 60;
    case _TimerMode.longBreak:
      return _longBreakDuration * 60;
  }
}

/// Màu accent theo mode.
Color _accentColorForMode(_TimerMode mode) {
  switch (mode) {
    case _TimerMode.pomodoro:
      return const Color(0xFFFF6B6B);
    case _TimerMode.shortBreak:
      return const Color(0xFF2DC653);
    case _TimerMode.longBreak:
      return const Color(0xFF6366F1);
  }
}

/// Label theo mode.
String _labelForMode(_TimerMode mode) {
  switch (mode) {
    case _TimerMode.pomodoro:
      return 'Focus Time';
    case _TimerMode.shortBreak:
      return 'Short Break';
    case _TimerMode.longBreak:
      return 'Long Break';
  }
}

/// PomodoroPage — Widget màn hình Pomodoro.
class PomodoroPage extends StatefulWidget {
  /// Tổng phút focus của user (từ DB).
  final int focusTime;
  /// Callback cập nhật focus time vào DB khi phiên kết thúc.
  final Function(int) onPomodoroComplete;

  const PomodoroPage({
    super.key,
    required this.focusTime,
    required this.onPomodoroComplete,
  });

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage> {
  /// Mode hiện tại.
  _TimerMode _mode = _TimerMode.pomodoro;
  /// Số giây còn lại.
  int _remainingSeconds = _pomodoroDuration * 60;
  /// True khi timer đang chạy.
  bool _isRunning = false;
  /// Số phiên pomodoro đã hoàn thành trong session hiện tại.
  int _completedSessions = 0;
  /// Timer instance.
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Progress cho circular indicator (0.0 → 1.0).
  double get _progress {
    final total = _totalSecondsForMode(_mode);
    return 1 - (_remainingSeconds / total);
  }

  /// Thời gian format MM:SS.
  String get _displayTime {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// Bắt đầu timer.
  void _startTimer() {
    if (_isRunning) return;
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _onTimerComplete();
      }
    });
  }

  /// Tạm dừng timer.
  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  /// Reset timer.
  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSecondsForMode(_mode);
    });
  }

  /// Bỏ qua: chuyển sang mode tiếp theo.
  void _skipTimer() {
    _timer?.cancel();
    _onTimerComplete();
  }

  /// Khi timer đếm về 0.
  void _onTimerComplete() {
    _timer?.cancel();
    setState(() => _isRunning = false);

    if (_mode == _TimerMode.pomodoro) {
      _completedSessions++;
      widget.onPomodoroComplete(_pomodoroDuration);

      final nextMode = _completedSessions % _sessionsBeforeLongBreak == 0
          ? _TimerMode.longBreak
          : _TimerMode.shortBreak;
      setState(() {
        _mode = nextMode;
        _remainingSeconds = _totalSecondsForMode(nextMode);
      });
    } else {
      setState(() {
        _mode = _TimerMode.pomodoro;
        _remainingSeconds = _totalSecondsForMode(_TimerMode.pomodoro);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final accentColor = _accentColorForMode(_mode);
    final modeLabel = _labelForMode(_mode);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Mode label chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  modeLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Circular timer
              SizedBox(
                width: 240,
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: CircularProgressIndicator(
                        value: _progress,
                        strokeWidth: 8,
                        backgroundColor: isDark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFE2E8F0),
                        valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _displayTime,
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w300,
                            color: AppDesignSystem.getTextColorPrimary(context),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          _isRunning ? 'Running' : 'Paused',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppDesignSystem.getTextColorSecondary(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Control buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _resetTimer,
                    icon: Icon(Icons.refresh, color: accentColor),
                    iconSize: 28,
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: _isRunning ? _pauseTimer : _startTimer,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [accentColor, accentColor.withValues(alpha: 0.8)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Icon(
                        _isRunning ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: _skipTimer,
                    icon: Icon(Icons.skip_next, color: accentColor),
                    iconSize: 28,
                  ),
                ],
              ),
              const SizedBox(height: 48),

              // Session info
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: AppDesignSystem.getCardBackground(context),
                  borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                  border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_fire_department, color: accentColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '$_completedSessions session${_completedSessions == 1 ? '' : 's'} today',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppDesignSystem.getTextColorPrimary(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.access_time, color: primaryColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.focusTime} min total',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppDesignSystem.getTextColorPrimary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
