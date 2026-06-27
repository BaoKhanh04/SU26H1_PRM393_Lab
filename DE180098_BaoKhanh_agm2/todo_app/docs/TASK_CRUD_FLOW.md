# LUỒNG THÊM — SỬA — XÓA TASK (TASK CRUD)

> Tài liệu mô tả chi tiết toàn bộ luồng Create, Read, Update, Delete cho task — từ UI click đến SQLite.

---

## 1. TỔNG QUAN KIẾN TRÚC

### 1.1 Các file tham gia

| File | Vai trò |
|---|---|
| `lib/screens/home_screen.dart` | **Central State Owner** — quản lý `_tasks`, gọi DB, truyền props |
| `lib/database/database_service.dart` | Singleton — giao tiếp SQLite |
| `lib/services/backup_cache.dart` | Fallback — lưu task vào SharedPreferences |
| `lib/widgets/create_task_form.dart` | Bottom sheet tạo task mới |
| `lib/widgets/edit_task_dialog.dart` | Dialog chỉnh sửa task |
| `lib/widgets/task_card.dart` | Reusable card hiển thị task |
| `lib/widgets/task_detail_dialog.dart` | Dialog xem chi tiết + subtask |
| `lib/widgets/kanban_board.dart` | Widget Kanban (2 cột, theo ngày) |
| `lib/screens/kanban_board_page.dart` | Screen Kanban (3 cột, theo status) |
| `lib/models/task_model.dart` | Data model cho task và subtask |

### 1.2 Mô hình dữ liệu

**Primary storage:** SQLite (bảng `tasks` + `subtasks`)
**Backup storage:** SharedPreferences (`backup_tasks_{userId}`)
**In-memory:** `HomeScreen._tasks`

### 1.3 SQLite Schema

```sql
CREATE TABLE tasks (
  id TEXT PRIMARY KEY,
  userId TEXT NOT NULL,
  title TEXT NOT NULL,          -- Lưu trường 'name' từ TaskModel
  description TEXT NOT NULL,
  category TEXT NOT NULL,        -- 'study'|'work'|'personal'|'health'
  priority TEXT NOT NULL,        -- 'high'|'medium'|'low'
  deadline TEXT,                -- ISO8601 string
  status TEXT NOT NULL,         -- 'todo'|'done'
  isCompleted INTEGER NOT NULL, -- 0|1
  createdAt TEXT NOT NULL,
  reminderMinutes INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
)

CREATE TABLE subtasks (
  id TEXT PRIMARY KEY,
  taskId TEXT NOT NULL,          -- FK → tasks.id
  title TEXT NOT NULL,           -- Lưu trường 'name' từ SubTaskModel
  isCompleted INTEGER NOT NULL,  -- 0|1
  FOREIGN KEY (taskId) REFERENCES tasks(id) ON DELETE CASCADE
)
```

> **Lưu ý:** Cột `title` trong DB lưu trường `name` của Dart model (do convention đặt tên khác nhau).

---

## 2. SƠ ĐỒ LUỒNG CRUD TỔNG THỂ

```
┌─ CREATE ──────────────────────────────────────────────────────────────┐
│                                                                       │
│  User bấm FAB → "+" → CreateTaskForm                                 │
│    └─ _submit()                                                      │
│          ├─ Validate: name ≥ 3 ký tự                                │
│          ├─ TaskModel(id, name, desc, category, priority, deadline)   │
│          └─ _addTask(task)                                           │
│                └─ DatabaseService.insertTask(task, userId)           │
│                      ├─ SQLite: INSERT INTO tasks (...)              │
│                      └─ BackupCache.saveTasks(userId, tasks)         │
│                            └─ SharedPreferences: backup_tasks_{uid}  │
│                                  └─ _loadData()                      │
│                                        └─ setState(() { _tasks = ... }) │
└───────────────────────────────────────────────────────────────────────┘

┌─ READ ────────────────────────────────────────────────────────────────┐
│                                                                       │
│  HomeScreen.initState()                                               │
│    └─ _loadData()                                                    │
│          ├─ DatabaseService.getTasksForUser(userId)                   │
│          │     ├─ SELECT * FROM tasks WHERE userId = ?                │
│          │     ├─ Với mỗi task: SELECT * FROM subtasks WHERE taskId │
│          │     └─ Map: 'title' → 'name', parse enums                │
│          │                                                           │
│          ├─ BackupCache.saveTasks(userId, tasks)                     │
│          │     └─ SharedPreferences: backup_tasks_{uid}              │
│          │                                                           │
│          └─ [Fallback] BackupCache.loadTasksAsync(userId)            │
│                └─ Khi SQLite lỗi: đọc từ SharedPreferences         │
└───────────────────────────────────────────────────────────────────────┘

┌─ UPDATE ──────────────────────────────────────────────────────────────┐
│                                                                       │
│  _toggleTask(task)                                                    │
│    └─ task.copyWith(                                                  │
│          isCompleted: !task.isCompleted,                               │
│          status: task.isCompleted ? TaskStatus.todo : TaskStatus.done │
│        )                                                              │
│          └─ DatabaseService.updateTask(updated)                        │
│                ├─ UPDATE tasks SET ... WHERE id = ?                   │
│                ├─ DELETE FROM subtasks WHERE taskId = ?               │
│                └─ INSERT INTO subtasks (...) [tái tạo subtasks]       │
│                      └─ _loadData()                                  │
│                                                                       │
│  _editTask(task)                                                      │
│    └─ EditTaskDialog → _save()                                       │
│          └─ DatabaseService.updateTask(updated)                       │
│                └─ _loadData()                                         │
└───────────────────────────────────────────────────────────────────────┘

┌─ DELETE ──────────────────────────────────────────────────────────────┐
│                                                                       │
│  _deleteTask(task)                                                    │
│    └─ DatabaseService.deleteTask(taskId)                              │
│          ├─ SQLite: DELETE FROM tasks WHERE id = ?                    │
│          └─ CASCADE: subtasks tự động xóa                            │
│                └─ _loadData()                                         │
└───────────────────────────────────────────────────────────────────────┘
```

---

## 3. CHI TIẾT TẠO TASK (CREATE)

---

### 3.1 Giao diện — `CreateTaskForm` (`lib/widgets/create_task_form.dart`)

```dart
class CreateTaskForm extends StatefulWidget {
  final void Function(TaskModel) onAdd;

  const CreateTaskForm({super.key, required this.onAdd});
}

class _CreateTaskFormState extends State<CreateTaskForm> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  TaskCategory _category = TaskCategory.work;
  TaskPriority _priority = TaskPriority.medium;
  DateTime? _deadline;
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    // Tạo TaskModel với ID timestamp
    final task = TaskModel(
      id: 'task_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      category: _category,
      priority: _priority,
      deadline: _deadline,
      status: TaskStatus.todo,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    widget.onAdd(task);  // Gọi HomeScreen._addTask(task)
    Navigator.pop(context); // Đóng bottom sheet
  }

  Future<void> _pickDeadline() async {
    // Bước 1: Chọn ngày
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (date == null || !mounted) return;

    // Bước 2: Chọn giờ
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;

    // Ghép ngày + giờ
    setState(() {
      _deadline = DateTime(
        date.year, date.month, date.day,
        time.hour, time.minute,
      );
    });
  }
}
```

### 3.2 Bottom Sheet trong HomeScreen

```dart
void _showAddManualBottomSheet() {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 16, right: 16, top: 16,
        bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
      ),
      child: CreateTaskForm(
        onAdd: (task) {
          _addTask(task);       // Thêm vào DB
          Navigator.pop(ctx);   // Đóng bottom sheet
        },
      ),
    ),
  );
}
```

### 3.3 Lưu vào Database — `DatabaseService.insertTask()`

```dart
Future<int> insertTask(TaskModel task, String userId) async {
  final db = await database;

  // Web fallback: thêm vào in-memory list
  if (kIsWeb) {
    _webTasks.add(task.toMap(userId));
    await _saveWebData();
    return 1;
  }

  // Mobile: INSERT vào SQLite
  return await db.transaction((txn) async {
    // 1. Insert task chính
    await txn.insert('tasks', task.toMap(userId));

    // 2. Insert từng subtask
    for (final subtask in task.subtasks) {
      await txn.insert('subtasks', subtask.toMap(task.id));
    }

    return 1;
  });
}
```

### 3.4 HomeScreen callback

```dart
void _addTask(TaskModel task) async {
  try {
    await DatabaseService.instance.insertTask(task, _currentUser!.id);
    await _loadData();  // Quan trọng: reload để update UI
    _snackBar('Đã thêm task!');
  } catch (e) {
    _snackBar('Lỗi: $e');
  }
}
```

---

## 4. CHI TIẾT ĐỌC TASK (READ)

---

### 4.1 Load tất cả tasks — `DatabaseService.getTasksForUser()`

```dart
Future<List<TaskModel>> getTasksForUser(String userId) async {
  final db = await database;

  if (kIsWeb) {
    // Web: đọc từ in-memory
    return _webTasks
        .where((t) => t['userId'] == userId)
        .map((t) => TaskModel.fromMap(t))
        .toList();
  }

  // Mobile: đọc từ SQLite
  final taskMaps = await db.query(
    'tasks',
    where: 'userId = ?',
    whereArgs: [userId],
    orderBy: 'createdAt DESC',
  );

  final tasks = <TaskModel>[];
  for (final taskMap in taskMaps) {
    // Đọc subtasks cho mỗi task
    final subtaskMaps = await db.query(
      'subtasks',
      where: 'taskId = ?',
      whereArgs: [taskMap['id']],
    );

    final subtasks = subtaskMaps.map((s) => SubTaskModel.fromMap(s)).toList();
    tasks.add(TaskModel.fromMap(taskMap, subtasks: subtasks));
  }

  return tasks;
}
```

### 4.2 HomeScreen load data

```dart
Future<void> _loadData() async {
  try {
    // 1. Đọc tasks từ SQLite
    final tasks = await DatabaseService.instance
        .getTasksForUser(_currentUser!.id);

    // 2. Đọc focus time
    final focusMinutes = await DatabaseService.instance
        .getUserFocusTime(_currentUser!.id);

    // 3. Tính completion history
    final completionHistory = tasks
        .where((t) => t.isCompleted || t.status == TaskStatus.done)
        .map((t) => t.updatedAt ?? t.createdAt)
        .toList();

    // 4. Lưu backup vào SharedPreferences
    await _saveBackupCache(tasks);

    // 5. Update state → rebuild UI
    setState(() {
      _tasks = tasks;
      _focusMinutes = focusMinutes;
      _completionHistory = completionHistory;
    });
  } catch (e) {
    // Fallback: đọc từ SharedPreferences
    try {
      final cached = await BackupCache.loadTasksAsync(_currentUser!.id);
      final tasks = cached.map((m) => TaskModel.fromMap(m)).toList();
      setState(() => _tasks = tasks);
    } catch (_) {
      // Hoàn toàn thất bại
    }
  }
}
```

### 4.3 Backup Cache

```dart
Future<void> _saveBackupCache(List<TaskModel> tasks) async {
  try {
    final maps = tasks.map((t) => t.toMap(_currentUser!.id)).toList();
    await BackupCache.saveTasks(_currentUser!.id, maps);
  } catch (_) {}
}
```

### 4.4 Lưu ý quan trọng: `_loadData()` được gọi SAU mỗi thao tác

```dart
// Sau CREATE
_addTask(task)     → await insertTask() → await _loadData()

// Sau UPDATE
_toggleTask(task)  → await updateTask() → await _loadData()
_editTask(task)     → await updateTask() → await _loadData()

// Sau DELETE
_deleteTask(task)  → await deleteTask() → await _loadData()
```

> **Tại sao?** Vì `HomeScreen._tasks` là state duy nhất trong RAM. SQLite là persistent storage, nhưng `_tasks` là in-memory copy để UI hiển thị. Mỗi thao tác DB xong → gọi `_loadData()` để sync RAM với DB.

---

## 5. CHI TIẾT TOGGLE TASK (UPDATE)

---

### 5.1 Toggle logic — `_toggleTask()`

```dart
void _toggleTask(TaskModel task) async {
  // Tính trạng thái mới:
  // - Nếu đang incomplete → complete
  // - Nếu đang complete → incomplete
  final updated = task.copyWith(
    isCompleted: !task.isCompleted,
    status: !task.isCompleted ? TaskStatus.done : TaskStatus.todo,
    updatedAt: DateTime.now(),  // Cập nhật thời gian thay đổi
  );

  try {
    await DatabaseService.instance.updateTask(updated);
    await _loadData();
  } catch (e) {
    _snackBar('Lỗi khi cập nhật: $e');
  }
}
```

### 5.2 `DatabaseService.updateTask()`

```dart
Future<int> updateTask(TaskModel task) async {
  final db = await database;

  if (kIsWeb) {
    // Web: tìm và update trong in-memory list
    final idx = _webTasks.indexWhere((t) => t['id'] == task.id);
    if (idx >= 0) _webTasks[idx] = task.toMap(task.userId);
    await _saveWebData();
    return 1;
  }

  return await db.transaction((txn) async {
    // 1. UPDATE task chính
    await txn.update(
      'tasks',
      task.toMap(task.userId),
      where: 'id = ?',
      whereArgs: [task.id],
    );

    // 2. XÓA tất cả subtasks cũ
    await txn.delete(
      'subtasks',
      where: 'taskId = ?',
      whereArgs: [task.id],
    );

    // 3. INSERT lại subtasks mới
    for (final subtask in task.subtasks) {
      await txn.insert('subtasks', subtask.toMap(task.id));
    }

    return 1;
  });
}
```

---

## 6. CHI TIẾT SỬA TASK (UPDATE)

---

### 6.1 `EditTaskDialog` — `lib/widgets/edit_task_dialog.dart`

```dart
class EditTaskDialog extends StatefulWidget {
  final TaskModel task;
  final void Function(TaskModel) onSave;

  const EditTaskDialog({
    super.key,
    required this.task,
    required this.onSave,
  });
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TaskCategory _category;
  late TaskPriority _priority;
  DateTime? _deadline;
  int _reminderMinutes = 0;

  void _save() {
    // Validate
    if (_nameController.text.trim().length < 3) return;

    // Tạo updated model — GIỮ NGUYÊN subtasks
    final updated = widget.task.copyWith(
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      category: _category,
      priority: _priority,
      deadline: _deadline,
      reminderMinutes: _reminderMinutes,
      updatedAt: DateTime.now(),
    );

    widget.onSave(updated);  // Gọi HomeScreen._editTask(task)
    Navigator.pop(context);   // Đóng dialog
  }
}
```

### 6.2 HomeScreen callback

```dart
void _editTask(TaskModel task) async {
  try {
    await DatabaseService.instance.updateTask(task);
    await _loadData();
    _snackBar('Đã cập nhật task!');
  } catch (e) {
    _snackBar('Lỗi: $e');
  }
}
```

---

## 7. CHI TIẾT XÓA TASK (DELETE)

---

### 7.1 Task Card swipe — `TaskCard`

```dart
Dismissible(
  key: Key(task.id),
  direction: DismissDirection.endToStart,
  confirmDismiss: (_) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${task.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  },
  onDismissed: (_) => onDelete(),  // Gọi HomeScreen._deleteTask(task)
  background: Container(...),         // Red background với icon delete
)
```

### 7.2 `DatabaseService.deleteTask()`

```dart
Future<int> deleteTask(String taskId) async {
  final db = await database;

  if (kIsWeb) {
    _webTasks.removeWhere((t) => t['id'] == taskId);
    _webSubtasks.removeWhere((s) => s['taskId'] == taskId);
    await _saveWebData();
    return 1;
  }

  // Mobile: CASCADE DELETE tự động xóa subtasks
  return await db.delete(
    'tasks',
    where: 'id = ?',
    whereArgs: [taskId],
  );
}
```

> **CASCADE DELETE:** Khi xóa task, `ON DELETE CASCADE` trong SQLite schema tự động xóa tất cả subtasks liên quan. Không cần xóa thủ công.

### 7.3 Bulk delete

```dart
void _deleteTasks(List<String> taskIds) async {
  try {
    for (final id in taskIds) {
      await DatabaseService.instance.deleteTask(id);
    }
    await _loadData();
    _snackBar('Đã xóa ${taskIds.length} task');
  } catch (e) {
    _snackBar('Lỗi: $e');
  }
}
```

---

## 8. LUỒNG KANBAN BOARD (DRAG & DROP)

### 8.1 Widget hierarchy

```
HomeScreen
  └─ KanbanBoardScreen (nếu tab = 2)
        └─ KanbanBoard (2 cột: To Do + Done)
              ├─ _KanbanColumn (To Do)
              │     ├─ DragTarget<TaskModel>
              │     │     └─ _CompactKanbanCard
              │     │           └─ LongPressDraggable<TaskModel>
              │     └─ TaskList (tasks where status == todo)
              │
              └─ _KanbanColumn (Done)
                    └─ DragTarget<TaskModel>
                          └─ TaskList (tasks where status == done)
```

### 8.2 Drag & Drop mechanism

```dart
// TRÊN TASK CARD
LongPressDraggable<TaskModel>(
  data: task,              // Gắn task vào drag data
  feedback: Material(      // Widget hiển thị khi kéo
    child: TaskCard(
      task: task,
      isDragging: true,   // Highlight
    ),
  ),
  childWhenDragging: Opacity(  // Widget thay thế tại vị trí gốc
    opacity: 0.3,
    child: TaskCard(task: task),
  ),
)

// TRÊN CỘT
DragTarget<TaskModel>(
  onAcceptWithDetails: (details) {
    // Khi thả task vào cột này
    onReorder(details.data, newStatus);  // Gọi HomeScreen
  },
  builder: (context, candidateData, rejectedData) {
    // candidateData không rỗng = có task đang hover qua
    return Container(
      color: candidateData.isNotEmpty
          ? columnColor.withValues(alpha: 0.05)
          : Colors.transparent,
      child: ...
    );
  },
)
```

### 8.3 Trạng thái Kanban columns

| Cột | Điều kiện | Màu |
|---|---|---|
| **To Do** | `status == TaskStatus.todo` | Xanh nhạt |
| **In Progress** | `status == TaskStatus.todo && isCompleted` | Vàng nhạt |
| **Done** | `status == TaskStatus.done` | Xanh lá nhạt |

---

## 9. DATA MODEL — `TaskModel`

```dart
class TaskModel {
  final String id;                  // VD: "task_1712345678900"
  final String name;                // Tên công việc
  final String description;          // Mô tả chi tiết
  final TaskCategory category;      // study|work|personal|health
  final TaskPriority priority;       // high|medium|low
  final DateTime? deadline;         // Hạn chót
  final TaskStatus status;          // todo|done
  final bool isCompleted;           // Đã hoàn thành chưa
  final DateTime createdAt;         // Ngày tạo
  final DateTime? updatedAt;        // Ngày cập nhật cuối
  final int reminderMinutes;         // Nhắc trước (phút)
  final List<SubTaskModel> subtasks;

  // Kiểm tra quá hạn
  bool get isOverdue =>
    deadline != null &&
    deadline!.isBefore(DateTime.now()) &&
    !isCompleted;
}

class SubTaskModel {
  final String id;
  final String name;
  bool isCompleted;
}
```

### Chuyển đổi DB ↔ Model

```dart
// Từ DB row → TaskModel
factory TaskModel.fromMap(Map<String, dynamic> map, {List<SubTaskModel>? subtasks}) {
  return TaskModel(
    id: map['id'],
    name: map['title'],             // DB: 'title' → Model: 'name'
    description: map['description'],
    category: TaskCategory.values.firstWhere(
      (e) => e.name == map['category'],
      orElse: () => TaskCategory.work,
    ),
    priority: TaskPriority.values.firstWhere(
      (e) => e.name == map['priority'],
      orElse: () => TaskPriority.medium,
    ),
    deadline: map['deadline'] != null
        ? DateTime.parse(map['deadline'])
        : null,
    status: TaskStatus.values.firstWhere(
      (e) => e.name == map['status'],
      orElse: () => TaskStatus.todo,
    ),
    isCompleted: map['isCompleted'] == 1,
    createdAt: DateTime.parse(map['createdAt']),
    subtasks: subtasks ?? [],
  );
}

// Từ TaskModel → DB row
Map<String, dynamic> toMap(String userId) {
  return {
    'id': id,
    'userId': userId,
    'title': name,                  // Model: 'name' → DB: 'title'
    'description': description,
    'category': category.name,
    'priority': priority.name,
    'deadline': deadline?.toIso8601String(),
    'status': status.name,
    'isCompleted': isCompleted ? 1 : 0,
    'createdAt': createdAt.toIso8601String(),
    'reminderMinutes': reminderMinutes,
  };
}
```

---

## 10. BẢNG TÓM TẮT CÁC HÀM CRUD

| Hàm | File | Mô tả |
|---|---|---|
| `_addTask(task)` | `home_screen.dart` | Thêm 1 task → DB → `_loadData()` |
| `_addTasks(tasks)` | `home_screen.dart` | Batch thêm nhiều task → DB → `_loadData()` |
| `_toggleTask(task)` | `home_screen.dart` | Toggle complete → DB → `_loadData()` |
| `_editTask(task)` | `home_screen.dart` | Cập nhật task → DB → `_loadData()` |
| `_deleteTask(task)` | `home_screen.dart` | Xóa task → DB → `_loadData()` |
| `_deleteTasks(ids)` | `home_screen.dart` | Batch xóa → DB → `_loadData()` |
| `_loadData()` | `home_screen.dart` | Đọc toàn bộ tasks từ DB |
| `_showAddManualBottomSheet()` | `home_screen.dart` | Mở CreateTaskForm |
| `CreateTaskForm._submit()` | `create_task_form.dart` | Validate + gọi callback |
| `EditTaskDialog._save()` | `edit_task_dialog.dart` | Validate + gọi callback |
| `insertTask(task, userId)` | `database_service.dart` | INSERT task + subtasks |
| `getTasksForUser(userId)` | `database_service.dart` | SELECT tasks + subtasks |
| `updateTask(task)` | `database_service.dart` | UPDATE task + DELETE/INSERT subtasks |
| `deleteTask(taskId)` | `database_service.dart` | DELETE task (CASCADE subtasks) |
| `saveTasks(userId, maps)` | `backup_cache.dart` | Backup vào SharedPreferences |
| `loadTasksAsync(userId)` | `backup_cache.dart` | Đọc backup từ SharedPreferences |
