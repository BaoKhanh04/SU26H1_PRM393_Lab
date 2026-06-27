import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/models/user_model.dart';
import 'package:todo_app/models/weather_model.dart';
import 'package:todo_app/models/recommendation_model.dart';
import 'package:todo_app/services/location_service.dart';
import 'package:todo_app/services/weather_service.dart';
import 'package:todo_app/services/gemini_service.dart';
import 'package:todo_app/widgets/create_task_form.dart';
import 'package:todo_app/widgets/pomodoro_timer.dart';
import 'package:todo_app/widgets/edit_task_dialog.dart';
import 'package:todo_app/widgets/ai_task_dialog.dart';
import 'package:todo_app/widgets/location_picker.dart';
import 'package:todo_app/services/auth_service.dart';
import 'package:todo_app/database/database_service.dart';
import 'package:todo_app/services/backup_cache.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/widgets/app_button.dart';
import 'package:todo_app/screens/kanban_board_screen.dart';
import 'package:todo_app/screens/task_manager_screen.dart';
import 'package:todo_app/screens/statistics_screen.dart';
import 'package:todo_app/screens/settings_screen.dart';
import 'package:todo_app/screens/profile_screen.dart';
import 'package:todo_app/screens/dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onThemeToggle;
  final void Function(ThemeMode) onThemeSet;
  final VoidCallback onLogout;

  const HomeScreen({
    super.key,
    required this.themeMode,
    required this.onThemeToggle,
    required this.onThemeSet,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<TaskModel> _tasks = [];
  final List<DateTime> _completionHistory = [];
  int _activeNavIndex = 0;
  final int _pomodoroSessions = 0;
  DateTime _boardDate = DateTime.now();
  UserModel? _currentUser;
  int _focusMinutes = 0;
  int _tasksSubTabIndex = 0;
  int _tasksDeadlineFilterIndex = 0;

  // Session-level: location + weather + AI advice (survive navigation, cleared on logout).
  CachedLocation? _sessionLocation;
  WeatherModel? _sessionWeather;
  RecommendationModel? _sessionAdvice;
  bool _sessionAdviceLoading = false;

  @override
  void initState() {
    super.initState();
    _currentUser = AuthService.currentUser;
    _loadData();
  }

  Future<void> _loadData() async {
    if (_currentUser != null) {
      try {
        final tasks = await DatabaseService.instance.getTasksForUser(_currentUser!.id);
        final focus = await DatabaseService.instance.getUserFocusTime(_currentUser!.id);
        setState(() {
          _tasks.clear();
          _tasks.addAll(tasks);
          _focusMinutes = focus;
          _completionHistory.clear();
          for (final t in tasks) {
            if (t.isCompleted) {
              _completionHistory.add(t.createdAt);
            }
          }
        });
        await _saveBackupCache();
      } catch (e) {
        final cached = await BackupCache.loadTasksAsync(_currentUser!.id);
        if (cached.isNotEmpty) {
          final restored = <TaskModel>[];
          for (final raw in cached) {
            try {
              final subs = (raw['subtasks'] as List<dynamic>? ?? const [])
                  .cast<Map<String, dynamic>>()
                  .map((s) => SubTaskModel.fromMap(s))
                  .toList();
              restored.add(TaskModel.fromMap(raw, subtasks: subs));
            } catch (_) {}
          }
          if (restored.isNotEmpty) {
            setState(() {
              _tasks.clear();
              _tasks.addAll(restored);
              _completionHistory.clear();
              for (final t in restored) {
                if (t.isCompleted) _completionHistory.add(t.createdAt);
              }
            });
          }
        }
      }
      // Generate session advice after loading tasks.
      await _generateSessionAdvice();
    }
  }

  /// Get today's incomplete tasks for AI advice.
  List<TaskModel> _getTodayTasks() {
    final now = DateTime.now();
    return _tasks.where((t) {
      if (t.deadline == null || t.isCompleted) return false;
      return t.deadline!.year == now.year &&
          t.deadline!.month == now.month &&
          t.deadline!.day == now.day;
    }).toList();
  }

  /// Generate and cache AI advice for the current user-selected location.
  /// - Runs once on login.
  /// - Defaults to Da Nang if no user preference exists.
  /// - Uses per-location SharedPreferences cache (12h TTL) for instant restore.
  Future<void> _generateSessionAdvice({bool forceRefresh = false}) async {
    if (_sessionAdviceLoading || (_sessionAdvice != null && !forceRefresh)) return;
    setState(() => _sessionAdviceLoading = true);

    try {
      final locationService = LocationService.instance;
      CachedLocation? location = await locationService.getUserLocation();
      if (location == null) {
        location = CachedLocation(
          latitude: 16.0544,
          longitude: 108.2022,
          city: 'Da Nang',
          fetchedAt: DateTime.now(),
        );
        await locationService.saveUserLocation(location);
      }

      final weatherService = WeatherService.instance;
      final weather = await weatherService.fetchCurrentWeather(
        location.latitude,
        location.longitude,
        forceRefresh: forceRefresh,
      );

      final locationKey = location.locationKey;

      RecommendationModel advice;
      if (!forceRefresh) {
        final cachedAdviceJson = await locationService.getCachedAdviceJson(locationKey);
        if (cachedAdviceJson != null && cachedAdviceJson.isNotEmpty) {
          try {
            final parsed = jsonDecode(cachedAdviceJson) as Map<String, dynamic>;
            advice = RecommendationModel.fromJson(parsed, _currentUser?.username ?? 'User');
          } catch (_) {
            advice = await _callGemini(locationKey, location, weather);
          }
        } else {
          advice = await _callGemini(locationKey, location, weather);
        }
      } else {
        advice = await _callGemini(locationKey, location, weather);
      }

      if (!mounted) return;
      setState(() {
        _sessionLocation = location;
        _sessionWeather = weather;
        _sessionAdvice = advice;
        _sessionAdviceLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _sessionAdviceLoading = false);
      }
    }
  }

  Future<RecommendationModel> _callGemini(
    String locationKey,
    CachedLocation location,
    WeatherModel weather,
  ) async {
      final geminiService = GeminiService.instance;
    final advice = await geminiService.getWeatherRecommendations(
      username: _currentUser?.username ?? 'User',
      weather: weather,
      city: location.city,
      tasks: _getTodayTasks(),
    );

    // Cache advice per location for 12h.
    try {
      final adviceJson = jsonEncode({
        'greeting': advice.greeting,
        'today': advice.today,
        'recommended': advice.recommended,
        'avoid': advice.avoid,
      });
      final locationService = LocationService.instance;
      await locationService.cacheAdviceJson(locationKey, adviceJson);
    } catch (_) {}

    return advice;
  }

  /// Refresh session advice (pull-to-refresh on Dashboard).
  Future<void> _refreshSessionAdvice() async {
    await _loadData();

    if (_sessionLocation != null) {
      final locationService = LocationService.instance;
      await locationService.clearAdviceCache();
    }

    setState(() {
      _sessionAdvice = null;
      _sessionAdviceLoading = true;
    });
    await _generateSessionAdvice(forceRefresh: true);
  }

  Future<void> _saveBackupCache() async {
    if (_currentUser == null) return;
    final maps = _tasks.map((t) => t.toMap(_currentUser!.id)).toList();
    final enriched = maps.map((m) {
      final t = _tasks.firstWhere((x) => x.id == m['id'], orElse: () => _tasks.first);
      return {
        ...m,
        'subtasks': t.subtasks.map((s) => s.toMap(t.id)).toList(),
      };
    }).toList();
    await BackupCache.saveTasks(_currentUser!.id, enriched);
  }

  int get _totalTasks => _tasks.length;
  int get _completedTasks =>
      _tasks.where((t) => t.status == TaskStatus.done || t.isCompleted).length;
  int get _pendingTasks => _totalTasks - _completedTasks;
  int get _overdueTasks =>
      _tasks.where((t) => t.isOverdue).length;
  double get _completionRate =>
      _totalTasks > 0 ? _completedTasks / _totalTasks : 0.0;

  void _addTask(TaskModel task) async {
    if (_currentUser != null) {
      final taskWithUser = task.copyWith(userId: _currentUser!.id);
      await DatabaseService.instance.insertTask(taskWithUser, _currentUser!.id);
      await _loadData();
      _snackBar('Task added!', const Color(0xFF2DC653));
    }
  }

  void _addTasks(List<TaskModel> tasks) async {
    if (_currentUser != null) {
      for (final t in tasks) {
        final taskWithUser = t.copyWith(userId: _currentUser!.id);
        await DatabaseService.instance.insertTask(taskWithUser, _currentUser!.id);
      }
      await _loadData();
      _snackBar('${tasks.length} tasks added!', const Color(0xFF2DC653));
    }
  }

  void _deleteTasks(List<TaskModel> tasks) async {
    for (final t in tasks) {
      await DatabaseService.instance.deleteTask(t.id);
    }
    await _loadData();
    _snackBar('${tasks.length} tasks deleted', null);
  }

  void _toggleTask(TaskModel task) async {
    final updated = task.copyWith(
      isCompleted: !task.isCompleted,
      status: !task.isCompleted ? TaskStatus.done : TaskStatus.todo,
    );
    await DatabaseService.instance.updateTask(updated);
    await _loadData();
  }

  void _deleteTask(TaskModel task) async {
    await DatabaseService.instance.deleteTask(task.id);
    await _loadData();
    _snackBar('Task deleted', null);
  }

  Future<void> _changeLocation(CachedLocation newLocation) async {
    setState(() {
      _sessionLocation = newLocation;
      _sessionAdvice = null;
      _sessionAdviceLoading = true;
    });

      final locationService = LocationService.instance;
    await locationService.clearWeatherCache();
    await locationService.clearAdviceCache();
    await locationService.saveUserLocation(newLocation);

    try {
      final weatherService = WeatherService.instance;
      final weather = await weatherService.fetchCurrentWeather(
        newLocation.latitude,
        newLocation.longitude,
      );

      final locationKey = newLocation.locationKey;
      final advice = await _callGemini(locationKey, newLocation, weather);

      if (!mounted) return;
      setState(() {
        _sessionWeather = weather;
        _sessionAdvice = advice;
        _sessionAdviceLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _sessionAdviceLoading = false);
      }
    }
  }

  void _openLocationPicker() async {
    final result = await showModalBottomSheet<CachedLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => LocationPickerSheet(
        currentLocation: _sessionLocation,
      ),
    );

    if (result != null) {
      _changeLocation(result);
    }
  }

  void _editTask(TaskModel task) {
    showDialog(
      context: context,
      builder: (ctx) => EditTaskDialog(
        task: task,
        onSave: (updated) async {
          await DatabaseService.instance.updateTask(updated);
          await _loadData();
          _snackBar('Task updated!', const Color(0xFF0D9488));
        },
      ),
    );
  }

  void _updateTaskStatus(TaskModel task, TaskStatus newStatus) async {
    final updated = task.copyWith(
      status: newStatus,
      isCompleted: newStatus == TaskStatus.done,
    );
    await DatabaseService.instance.updateTask(updated);
    await _loadData();
  }

  void _bulkUpdateStatus(List<TaskModel> selected, TaskStatus status) async {
    for (final task in selected) {
      final updated = task.copyWith(
        status: status,
        isCompleted: status == TaskStatus.done,
      );
      await DatabaseService.instance.updateTask(updated);
    }
    await _loadData();
  }


  void _snackBar(String msg, Color? color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: color,
        duration: Duration(seconds: color != null ? 2 : 3),
      ),
    );
  }

  void _onNavChanged(int i) {
    setState(() {
      _activeNavIndex = i;
      if (i != 1) {
        _tasksSubTabIndex = 0;
        _tasksDeadlineFilterIndex = 0;
      }
    });
  }

  void _navigateToTasksTab(int subTab, int deadlineFilter) {
    setState(() {
      _tasksSubTabIndex = subTab;
      _tasksDeadlineFilterIndex = deadlineFilter;
      _activeNavIndex = 1;
    });
  }

  void _showFabMenu(BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    final primaryColor = Theme.of(ctx).colorScheme.primary;
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Create Task',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            _buildFabOption(
              ctx,
              Icons.edit_note,
              'Create task manual',
              'Create task manually',
              primaryColor,
              () {
                Navigator.pop(sheetCtx);
                _showAddManualBottomSheet(ctx);
              },
              isDark,
            ),
            const SizedBox(height: 10),
            _buildFabOption(
              ctx,
              Icons.auto_awesome,
              'Create task by AI',
              'Generate tasks with AI',
              const Color(0xFF6366F1),
              () {
                Navigator.pop(sheetCtx);
                _showAiTaskDialog(ctx);
              },
              isDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFabOption(
    BuildContext ctx,
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
    bool isDark,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.1 : 0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color),
          ],
        ),
      ),
    );
  }

  void _showAddManualBottomSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (_, controller) => Container(
          decoration: BoxDecoration(
            color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetCtx).viewInsets.bottom),
          child: SingleChildScrollView(
            controller: controller,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(ctx).brightness == Brightness.dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CreateTaskForm(onAdd: (task) {
                    _addTask(task);
                    Navigator.pop(sheetCtx);
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAiTaskDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (dialogCtx) => AiTaskDialog(
        onAccept: _addTasks,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final wideScreen = MediaQuery.of(context).size.width >= 800;

    Widget body;
    switch (_activeNavIndex) {
      case 0:
        body = DashboardScreen(
          tasks: _tasks,
          username: _currentUser?.username ?? 'User',
          onToggle: _toggleTask,
          onEdit: _editTask,
          onMenuPressed: !wideScreen ? () => _scaffoldKey.currentState?.openDrawer() : null,
          onNavigateToTasks: _navigateToTasksTab,
          onRefreshAdvice: _refreshSessionAdvice,
          sessionLocation: _sessionLocation,
          sessionWeather: _sessionWeather,
          sessionAdvice: _sessionAdvice,
          adviceLoading: _sessionAdviceLoading,
          onChangeLocation: _openLocationPicker,
        );
        break;
      case 1:
        body = TaskManagerScreen(
          tasks: _tasks,
          onToggle: _toggleTask,
          onDelete: _deleteTask,
          onEdit: _editTask,
          onStatusChanged: _updateTaskStatus,
          onBulkDelete: _deleteTasks,
          onBulkStatusChange: _bulkUpdateStatus,
          onAddTask: _addTask,
          onAddTasks: _addTasks,
          onMenuPressed: !wideScreen ? () => _scaffoldKey.currentState?.openDrawer() : null,
          initialSubTab: _tasksSubTabIndex,
          initialDeadlineFilter: _tasksDeadlineFilterIndex,
          onSubTabChanged: (tab) => setState(() => _tasksSubTabIndex = tab),
          onDeadlineFilterChanged: (filter) => setState(() => _tasksDeadlineFilterIndex = filter),
        );
        break;
      case 2:
        body = _buildBoardView(wideScreen, isDark, primaryColor);
        break;
      case 3:
        body = _buildPomodoroView(isDark, primaryColor);
        break;
      case 4:
        body = _buildStatisticsView(isDark, primaryColor);
        break;
      case 5:
        body = _buildSettingsView(isDark, primaryColor);
        break;
      case 6:
        body = _buildProfileView(isDark, primaryColor);
        break;
      default:
        body = DashboardScreen(
          tasks: _tasks,
          username: _currentUser?.username ?? 'User',
          onToggle: _toggleTask,
          onEdit: _editTask,
          onMenuPressed: !wideScreen ? () => _scaffoldKey.currentState?.openDrawer() : null,
          onNavigateToTasks: _navigateToTasksTab,
          onRefreshAdvice: _refreshSessionAdvice,
          sessionLocation: _sessionLocation,
          sessionWeather: _sessionWeather,
          sessionAdvice: _sessionAdvice,
          adviceLoading: _sessionAdviceLoading,
          onChangeLocation: _openLocationPicker,
        );
    }

    return Scaffold(
      key: _scaffoldKey,
      drawer: !wideScreen ? _buildDrawer(context, isDark, primaryColor) : null,
      body: Row(
        children: [
          if (wideScreen) _buildSidebar(isDark, primaryColor),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: (!wideScreen && _activeNavIndex < 5) ? _buildBottomNav(isDark, primaryColor) : null,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFabMenu(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSidebar(bool isDark, Color primaryColor) {
    final navItems = [
      _SidebarItem(Icons.home_outlined, 'Dashboard', 0),
      _SidebarItem(Icons.list_alt, 'Tasks', 1),
      _SidebarItem(Icons.view_kanban, 'Kanban Board', 2),
      _SidebarItem(Icons.timer, 'Pomodoro', 3),
      _SidebarItem(Icons.bar_chart_rounded, 'Statistics', 4),
      _SidebarItem(Icons.settings, 'Settings', 5),
      _SidebarItem(Icons.person_outline, 'Profile', 6),
    ];

    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: AppDesignSystem.getCardBackground(context),
        border: Border(right: BorderSide(color: AppDesignSystem.getCardBorderColor(context))),
      ),
      child: Column(
        children: [
          const SizedBox(height: AppDesignSystem.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.lg),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppDesignSystem.sm),
                  decoration: BoxDecoration(color: primaryColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm)),
                  child: Icon(Icons.task_alt, color: primaryColor, size: 22),
                ),
                const SizedBox(width: AppDesignSystem.sm),
                Expanded(
                  child: Text(
                    'AI Tasks',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppDesignSystem.getTextColorPrimary(context)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDesignSystem.xl),
          const Divider(height: 1),
          const SizedBox(height: AppDesignSystem.sm),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: navItems.map((item) => _buildSidebarItem(item, isDark, primaryColor)).toList(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDesignSystem.lg),
            child: Row(
              children: [
                _buildMiniStat(const Color(0xFF0D9488), '$_totalTasks'),
                const SizedBox(width: AppDesignSystem.xs),
                _buildMiniStat(const Color(0xFF2DC653), '$_completedTasks'),
                const SizedBox(width: AppDesignSystem.xs),
                _buildMiniStat(const Color(0xFFFF6B6B), '$_overdueTasks'),
              ],
            ),
          ),
          const SizedBox(height: AppDesignSystem.sm),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(_SidebarItem item, bool isDark, Color primaryColor) {
    final isSelected = _activeNavIndex == item.index;
    final iconColor = isSelected ? primaryColor : AppDesignSystem.getTextColorSecondary(context);
    final textColor = isSelected ? primaryColor : AppDesignSystem.getTextColorSecondary(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.sm, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
          onTap: () => _onNavChanged(item.index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.md, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? primaryColor.withValues(alpha: isDark ? 0.15 : 0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
            ),
            child: Row(
              children: [
                Icon(item.icon, size: 20, color: iconColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(fontSize: 14, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: textColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(Color color, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppDesignSystem.sm),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm)),
        child: Center(child: Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color))),
      ),
    );
  }

  Widget _buildBottomNav(bool isDark, Color primaryColor) {
    return NavigationBar(
      selectedIndex: _activeNavIndex,
      onDestinationSelected: _onNavChanged,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Dashboard'),
        NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt), label: 'Tasks'),
        NavigationDestination(icon: Icon(Icons.view_kanban_outlined), selectedIcon: Icon(Icons.view_kanban), label: 'Board'),
        NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer), label: 'Pomodoro'),
        NavigationDestination(icon: Icon(Icons.bar_chart_rounded), selectedIcon: Icon(Icons.bar_chart_rounded), label: 'Stats'),
      ],
    );
  }

  Widget _buildBoardView(bool wideScreen, bool isDark, Color primaryColor) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: !wideScreen
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              )
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.view_kanban_outlined, size: 22, color: primaryColor),
              ),
        title: Text(
          'Kanban Board',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ),
      body: SafeArea(
        child: KanbanBoardScreen(
          tasks: _tasks,
          selectedDate: _boardDate,
          onDateChanged: (d) => setState(() => _boardDate = d),
          onStatusChanged: _updateTaskStatus,
          onToggle: _toggleTask,
          onDelete: _deleteTask,
          onEdit: _editTask,
          onSubtasksChanged: (task, subtasks) => setState(() => task.subtasks = subtasks),
        ),
      ),
    );
  }

  Widget _buildStatisticsView(bool isDark, Color primaryColor) {
    final wideScreen = MediaQuery.of(context).size.width >= 800;
    final categoryBreakdown = <String, int>{};
    for (final cat in TaskCategory.values) {
      categoryBreakdown[cat.label] = _tasks.where((t) => t.category == cat).length;
    }
    final priorityBreakdown = <String, int>{};
    for (final p in TaskPriority.values) {
      priorityBreakdown[p.label] = _tasks.where((t) => t.priority == p).length;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: !wideScreen
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              )
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.bar_chart_outlined, size: 22, color: primaryColor),
              ),
        title: Text(
          'Statistics',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ),
      body: SafeArea(
        child: StatisticsScreen(
          totalTasks: _totalTasks,
          completedTasks: _completedTasks,
          pendingTasks: _pendingTasks,
          completionRate: _completionRate,
          pomodoroSessions: _pomodoroSessions,
          overdueCount: _overdueTasks,
          categoryBreakdown: categoryBreakdown,
          priorityBreakdown: priorityBreakdown,
          overdueTasks: _tasks.where((t) => t.isOverdue).toList(),
          onEditTask: _editTask,
        ),
      ),
    );
  }

  Widget _buildPomodoroView(bool isDark, Color primaryColor) {
    final wideScreen = MediaQuery.of(context).size.width >= 800;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: !wideScreen
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              )
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.timer_outlined, size: 22, color: primaryColor),
              ),
        title: Text(
          'Pomodoro Timer',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          child: Column(
            children: [
              PomodoroTimer(
                onSessionComplete: () async {
                  if (_currentUser != null) {
                    await DatabaseService.instance.updateUserFocusTime(_currentUser!.id, 25);
                    await _loadData();
                  }
                },
              ),
              const SizedBox(height: 20),
              _buildFocusTips(isDark, primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsView(bool isDark, Color primaryColor) {
    final wideScreen = MediaQuery.of(context).size.width >= 800;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: !wideScreen
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              )
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.settings_outlined, size: 22, color: primaryColor),
              ),
        title: Text(
          'Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ),
      body: SafeArea(
        child: SettingsScreen(
          themeMode: widget.themeMode,
          onThemeChanged: widget.onThemeSet,
        ),
      ),
    );
  }

  Widget _buildProfileView(bool isDark, Color primaryColor) {
    final wideScreen = MediaQuery.of(context).size.width >= 800;
    return ProfileScreen(
      onMenuPressed: !wideScreen ? () => _scaffoldKey.currentState?.openDrawer() : null,
      onProfileUpdated: () {
        setState(() {
          _currentUser = AuthService.currentUser;
        });
      },
    );
  }



  Widget _buildFocusTips(bool isDark, Color primaryColor) {
    final tips = [
      (Icons.timer, '25 min work / 5 min break', primaryColor),
      (Icons.water_drop_outlined, 'Stay hydrated during breaks', const Color(0xFF6366F1)),
      (Icons.visibility_off_outlined, 'Avoid phone during focus time', const Color(0xFFFF6B6B)),
      (Icons.self_improvement, 'Take a short walk after 4 sessions', const Color(0xFF2DC653)),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? const Color(0xFF1E3A3A) : const Color(0xFFCCFBF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Focus Tips', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
          const SizedBox(height: 12),
          ...tips.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: t.$3.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Icon(t.$1, size: 16, color: t.$3)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(t.$2, style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A8B8) : const Color(0xFF64748B)))),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Map<String, dynamic> _getAvatarData(String? avatarId) {
    switch (avatarId) {
      case 'avatar_2':
        return {'color': const Color(0xFF0D9488), 'icon': Icons.work_outline};
      case 'avatar_3':
        return {'color': const Color(0xFFEC4899), 'icon': Icons.favorite_outline};
      case 'avatar_4':
        return {'color': const Color(0xFFFFC857), 'icon': Icons.coffee_outlined};
      case 'avatar_5':
        return {'color': const Color(0xFF2DC653), 'icon': Icons.code};
      case 'avatar_6':
        return {'color': const Color(0xFFFF6B6B), 'icon': Icons.flight_takeoff};
      case 'avatar_1':
      default:
        return {'color': const Color(0xFF6366F1), 'icon': Icons.school_outlined};
    }
  }

  String _formatFocusTime(int minutes) {
    if (minutes < 60) return '$minutes mins';
    final hours = (minutes / 60).toStringAsFixed(1);
    if (hours.endsWith('.0')) {
      return '${hours.substring(0, hours.length - 2)} hrs';
    }
    return '$hours hrs';
  }

  Widget _buildDrawer(BuildContext context, bool isDark, Color primaryColor) {
    final avatarData = _getAvatarData(_currentUser?.avatar);

    return Drawer(
      backgroundColor: AppDesignSystem.getScaffoldBackground(context),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            if (_currentUser != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(AppDesignSystem.lg, 56, AppDesignSystem.lg, AppDesignSystem.lg),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF6366F1), Color(0xFF4F46E5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.25),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 3),
                          ),
                          child: CircleAvatar(
                            radius: 28,
                            backgroundColor: avatarData['color'],
                            child: Icon(avatarData['icon'], color: Colors.white, size: 26),
                          ),
                        ),
                        const SizedBox(width: AppDesignSystem.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentUser!.username,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _currentUser!.email,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDesignSystem.xl),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildDrawerStatItem(
                            'Completed',
                            '$_completedTasks',
                            Icons.check_circle_outline,
                            const Color(0xFF10B981),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          _buildDrawerStatItem(
                            'Focus Time',
                            _formatFocusTime(_focusMinutes),
                            Icons.timer_outlined,
                            const Color(0xFFFBBF24),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppDesignSystem.lg, horizontal: AppDesignSystem.md),
                child: Column(
                  children: [
                    _buildDrawerNavItem(Icons.home_outlined, 'Dashboard', 0, isDark, primaryColor),
                    _buildDrawerNavItem(Icons.list_alt, 'Tasks', 1, isDark, primaryColor),
                    _buildDrawerNavItem(Icons.view_kanban, 'Kanban Board', 2, isDark, primaryColor),
                    _buildDrawerNavItem(Icons.timer, 'Pomodoro Timer', 3, isDark, primaryColor),
                    _buildDrawerNavItem(Icons.bar_chart_rounded, 'Productivity Stats', 4, isDark, primaryColor),
                    _buildDrawerNavItem(Icons.settings, 'Settings', 5, isDark, primaryColor),
                    _buildDrawerNavItem(Icons.person_outline, 'My Profile', 6, isDark, primaryColor),

                    const SizedBox(height: AppDesignSystem.lg),
                    const Divider(),
                    const SizedBox(height: AppDesignSystem.lg),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.xs),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: AppDesignSystem.xs, bottom: AppDesignSystem.sm),
                            child: Text(
                              'Theme Mode',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppDesignSystem.getTextColorSecondary(context),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              _buildDrawerThemeOption(ThemeMode.system, 'System', Icons.settings_suggest_outlined, isDark, primaryColor),
                              const SizedBox(width: AppDesignSystem.xs),
                              _buildDrawerThemeOption(ThemeMode.light, 'Light', Icons.light_mode_outlined, isDark, primaryColor),
                              const SizedBox(width: AppDesignSystem.xs),
                              _buildDrawerThemeOption(ThemeMode.dark, 'Dark', Icons.dark_mode_outlined, isDark, primaryColor),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppDesignSystem.lg),
              child: SizedBox(
                width: double.infinity,
                child: AppButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    // Clear session advice on logout — fresh advice will be generated on next login.
                    setState(() {
                      _sessionLocation = null;
                      _sessionWeather = null;
                      _sessionAdvice = null;
                      _sessionAdviceLoading = false;
                    });
                    await AuthService.logout();
                    widget.onLogout();
                  },
                  text: 'Log Out',
                  icon: const Icon(Icons.logout, size: 16),
                  style: AppButtonStyle.ghost,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildDrawerNavItem(
    IconData icon,
    String label,
    int index,
    bool isDark,
    Color primaryColor,
  ) {
    final isSelected = _activeNavIndex == index;
    final iconColor = isSelected ? primaryColor : AppDesignSystem.getTextColorSecondary(context);
    final textColor = isSelected ? primaryColor : AppDesignSystem.getTextColorSecondary(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          onTap: () {
            Navigator.pop(context);
            _onNavChanged(index);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? primaryColor.withValues(alpha: isDark ? 0.12 : 0.08) : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
            ),
            child: Row(
              children: [
                if (isSelected) ...[
                  Container(
                    width: 3.5,
                    height: 16,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: textColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerThemeOption(
    ThemeMode mode,
    String label,
    IconData icon,
    bool isDark,
    Color primaryColor,
  ) {
    final isSelected = widget.themeMode == mode;
    final color = isSelected ? primaryColor : AppDesignSystem.getTextColorSecondary(context);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
        onTap: () => widget.onThemeSet(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor.withValues(alpha: isDark ? 0.2 : 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
            border: Border.all(
              color: isSelected ? primaryColor : AppDesignSystem.getInputBorderColor(context),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarItem {
  final IconData icon;
  final String label;
  final int index;
  _SidebarItem(this.icon, this.label, this.index);
}
