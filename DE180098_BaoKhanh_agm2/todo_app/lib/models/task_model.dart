/// task_model.dart — Model dữ liệu task, enum trạng thái, và subtask.
///
/// Chứa 3 enum + 2 model:
///
/// **Enum:**
/// - `TaskCategory` — loại task: Study, Work, Personal, Health
/// - `TaskPriority` — mức ưu tiên: High, Medium, Low
/// - `TaskStatus` — trạng thái: To Do, Done
///
/// **Model:**
/// - `SubTaskModel` — checklist con bên trong task chính
/// - `TaskModel` — task chính, có thể chứa danh sách SubTaskModel
///
/// Schema SQLite:
/// ```sql
/// CREATE TABLE tasks (
///   id TEXT PRIMARY KEY, userId TEXT NOT NULL,
///   title TEXT NOT NULL, description TEXT NOT NULL,
///   category TEXT NOT NULL, priority TEXT NOT NULL,
///   deadline TEXT, status TEXT NOT NULL,
///   isCompleted INTEGER NOT NULL, createdAt TEXT NOT NULL,
///   reminderMinutes INTEGER NOT NULL DEFAULT 0
/// )
/// CREATE TABLE subtasks (
///   id TEXT PRIMARY KEY, taskId TEXT NOT NULL,
///   title TEXT NOT NULL, isCompleted INTEGER NOT NULL
/// )
/// ```
import 'package:flutter/material.dart';

// ── TaskCategory ─────────────────────────────────────────────

/// Loại / danh mục của task.
///
/// Mỗi giá trị có màu sắc và icon riêng để phân biệt trực quan.
enum TaskCategory {
  study,
  work,
  personal,
  health;

  /// Nhãn hiển thị (dịch sang tiếng Anh).
  String get label {
    switch (this) {
      case TaskCategory.study:    return 'Study';
      case TaskCategory.work:     return 'Work';
      case TaskCategory.personal: return 'Personal';
      case TaskCategory.health:   return 'Health';
    }
  }

  /// Icon biểu diễn loại task.
  IconData get icon {
    switch (this) {
      case TaskCategory.study:    return Icons.school_outlined;
      case TaskCategory.work:     return Icons.work_outline;
      case TaskCategory.personal: return Icons.person_outline;
      case TaskCategory.health:   return Icons.favorite_outline;
    }
  }

  /// Màu biểu diễn loại task.
  Color get color {
    switch (this) {
      case TaskCategory.study:    return const Color(0xFF6366F1); // Tím
      case TaskCategory.work:     return const Color(0xFF0D9488); // Teal
      case TaskCategory.personal: return const Color(0xFFEC4899); // Hồng
      case TaskCategory.health:   return const Color(0xFFEF4444); // Đỏ
    }
  }
}

// ── TaskPriority ──────────────────────────────────────────────

/// Mức ưu tiên của task.
///
/// High = deadline gần nhất, cần làm trước.
enum TaskPriority {
  high,
  medium,
  low;

  /// Nhãn hiển thị.
  String get label {
    switch (this) {
      case TaskPriority.high:   return 'High';
      case TaskPriority.medium: return 'Medium';
      case TaskPriority.low:   return 'Low';
    }
  }

  /// Màu biểu diễn mức ưu tiên.
  /// `isDark` vì màu priority cần điều chỉnh theo theme.
  Color color(bool isDark) {
    switch (this) {
      case TaskPriority.high:   return const Color(0xFFFF6B6B); // Đỏ
      case TaskPriority.medium: return const Color(0xFFFFC857); // Cam
      case TaskPriority.low:   return const Color(0xFF2DC653); // Xanh
    }
  }
}

// ── TaskStatus ────────────────────────────────────────────────

/// Trạng thái hoàn thành của task.
enum TaskStatus {
  todo,
  done;

  String get label {
    switch (this) {
      case TaskStatus.todo: return 'To Do';
      case TaskStatus.done: return 'Done';
    }
  }
}

// ── SubTaskModel ─────────────────────────────────────────────

/// Checklist con bên trong task chính.
///
/// Ví dụ: Task "Hoàn thành bài tập Flutter" có SubTask:
/// ["Đọc đề bài", "Viết code", "Nộp bài"]
class SubTaskModel {
  String id;
  String name;
  bool isCompleted;

  SubTaskModel({
    required this.id,
    required this.name,
    this.isCompleted = false,
  });

  /// Tạo bản sao với một số trường thay đổi.
  SubTaskModel copyWith({
    String? id,
    String? name,
    bool? isCompleted,
  }) => SubTaskModel(
    id: id ?? this.id,
    name: name ?? this.name,
    isCompleted: isCompleted ?? this.isCompleted,
  );

  /// Tạo từ Map (SQLite: cột 'title', đánh dấu 'isCompleted' = 0/1).
  factory SubTaskModel.fromMap(Map<String, dynamic> map) => SubTaskModel(
    id: map['id'] as String,
    name: map['title'] as String,
    isCompleted: (map['isCompleted'] as int) == 1,
  );

  /// Chuyển thành Map (SQLite: lưu cột 'title', isCompleted = 1/0).
  Map<String, dynamic> toMap(String taskId) => {
    'id': id,
    'taskId': taskId,
    'title': name,
    'isCompleted': isCompleted ? 1 : 0,
  };
}

// ── TaskModel ───────────────────────────────────────────────

/// Model chính cho một công việc.
///
/// Thuộc tính:
/// - `name` (tiêu đề task)
/// - `description` (mô tả chi tiết)
/// - `category`, `priority`, `status` (enum)
/// - `deadline` (ngày giờ hạn chót, nullable)
/// - `subtasks` (danh sách checklist con)
/// - `isCompleted` (bool — đánh dấu hoàn thành)
/// - `reminderMinutes` (nhắc trước bao nhiêu phút)
class TaskModel {
  final String id;
  String name;
  String description;
  TaskCategory category;
  TaskPriority priority;
  DateTime? deadline;
  TaskStatus status;
  final DateTime createdAt;
  bool isCompleted;
  List<SubTaskModel> subtasks;
  String? userId;
  /// Số phút nhắc trước deadline. 0 = không nhắc.
  int reminderMinutes;

  TaskModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.category,
    required this.priority,
    this.deadline,
    this.status = TaskStatus.todo,
    DateTime? createdAt,
    this.isCompleted = false,
    List<SubTaskModel>? subtasks,
    this.userId,
    this.reminderMinutes = 0,
  })  : createdAt = createdAt ?? DateTime.now(),
        subtasks = subtasks ?? [];

  /// Trả về true nếu deadline đã qua và task chưa hoàn thành.
  bool get isOverdue {
    if (deadline == null || isCompleted) return false;
    return DateTime.now().isAfter(deadline!);
  }

  /// Số subtask đã hoàn thành.
  int get completedSubtasksCount =>
      subtasks.where((s) => s.isCompleted).length;

  /// Tạo bản sao với một số trường thay đổi (immutable update).
  TaskModel copyWith({
    String? id,
    String? name,
    String? description,
    TaskCategory? category,
    TaskPriority? priority,
    DateTime? deadline,
    TaskStatus? status,
    DateTime? createdAt,
    bool? isCompleted,
    List<SubTaskModel>? subtasks,
    String? userId,
    int? reminderMinutes,
  }) => TaskModel(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    category: category ?? this.category,
    priority: priority ?? this.priority,
    deadline: deadline ?? this.deadline,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    isCompleted: isCompleted ?? this.isCompleted,
    subtasks: subtasks ?? List.from(this.subtasks),
    userId: userId ?? this.userId,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
  );

  /// Tạo TaskModel từ Map (SQLite row).
  ///
  /// Chú ý: cột trong DB là 'title', trong model là 'name' — có sự khác biệt tên.
  factory TaskModel.fromMap(
    Map<String, dynamic> map, {
    List<SubTaskModel>? subtasks,
  }) {
    return TaskModel(
      id: map['id'] as String,
      name: map['title'] as String,
      description: map['description'] as String? ?? '',
      category: _parseCategory(map['category'] as String),
      priority: _parsePriority(map['priority'] as String),
      deadline: map['deadline'] != null
          ? DateTime.parse(map['deadline'] as String)
          : null,
      status: _parseStatus(map['status'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      isCompleted: (map['isCompleted'] as int) == 1,
      userId: map['userId'] as String?,
      reminderMinutes: map['reminderMinutes'] as int? ?? 0,
      subtasks: subtasks,
    );
  }

  /// Chuyển thành Map để lưu vào SQLite.
  ///
  /// Chú ý: trường 'name' được lưu thành cột 'title' trong DB.
  Map<String, dynamic> toMap(String uId) => {
    'id': id,
    'userId': uId,
    'title': name,
    'description': description,
    'category': category.name,
    'priority': priority.name,
    'deadline': deadline?.toIso8601String(),
    'status': status.name,
    'isCompleted': isCompleted ? 1 : 0,
    'createdAt': createdAt.toIso8601String(),
    'reminderMinutes': reminderMinutes,
  };

  // ── Static parser helpers ─────────────────────────────────

  static TaskCategory _parseCategory(String str) =>
      TaskCategory.values.firstWhere(
        (c) => c.name == str,
        orElse: () => TaskCategory.personal,
      );

  static TaskPriority _parsePriority(String str) =>
      TaskPriority.values.firstWhere(
        (p) => p.name == str,
        orElse: () => TaskPriority.medium,
      );

  static TaskStatus _parseStatus(String str) =>
      TaskStatus.values.firstWhere(
        (s) => s.name == str,
        orElse: () => TaskStatus.todo,
      );
}
