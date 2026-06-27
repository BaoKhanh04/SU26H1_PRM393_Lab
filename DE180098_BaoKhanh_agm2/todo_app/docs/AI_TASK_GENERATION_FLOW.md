# LUỒNG TẠO TASK BẰNG AI (AI TASK GENERATION)

> Tài liệu mô tả chi tiết luồng: user yêu cầu AI tạo task → AI sinh task → user chọn/chỉnh sửa → lưu vào database.

---

## 1. TỔNG QUAN KIẾN TRÚC

### 1.1 Các file tham gia

| File | Vai trò |
|---|---|
| `lib/services/gemini_service.dart` | Singleton — gọi Gemini API, parse JSON |
| `lib/core/constants/task_prompts.dart` | Prompt template cho AI |
| `lib/widgets/ai_task_dialog.dart` | Dialog chính + preview + edit |
| `lib/models/task_model.dart` | Data model cho task |
| `lib/screens/home_screen.dart` | Mở dialog, nhận kết quả, lưu vào DB |
| `lib/database/database_service.dart` | Insert tasks vào SQLite |

### 1.2 Sơ đồ luồng tổng thể

```
User bấm FAB → "+" → "Tạo bằng AI"
  │
  └─ _showAiTaskDialog()
        │
        └─ AiTaskDialog (bottom sheet)
              │
              ├─ User nhập: prompt + số lượng (1-10)
              └─ _generate()
                    │
                    ├─ TaskPrompts.generateTasksPrompt(quantity, userPrompt)
                    │     └─ Prompt: "Hãy tạo {n} task cho tôi: {prompt}"
                    │
                    ├─ GeminiService.generateTasks(prompt, quantity)
                    │     ├─ POST Gemini API (temperature: 0.7, maxTokens: 3072)
                    │     ├─ Retry 3 lần (3s, 8s)
                    │     ├─ Parse JSON → List<TaskModel>
                    │     └─ Fallback: tạo task mẫu nếu parse lỗi
                    │
                    └─ AiTaskPreviewDialog(tasks)
                          │
                          ├─ User chọn/deselect task
                          ├─ User edit task (_AiTaskEditDialog)
                          └─ _accept()
                                ├─ Generate new IDs
                                ├─ HomeScreen._addTasks(accepted)
                                └─ DatabaseService.insertTask(task, userId)
```

---

## 2. CHI TIẾT TỪNG LỚP

---

## 2.1 LỚP PROMPT — `lib/core/constants/task_prompts.dart`

### `generateTasksPrompt(quantity, userPrompt)`

```dart
String generateTasksPrompt(int quantity, String userPrompt) {
  return '''
Hãy tạo cho tôi đúng $quantity công việc (tasks) phù hợp với yêu cầu: "$userPrompt"

Yêu cầu:
1. Mỗi task phải có: name, description, category, priority, deadline
2. Deadline phải là ngày trong tương lai (1-30 ngày tới)
3. Trả về JSON array theo format:
[
  {
    "name": "Tên công việc",
    "description": "Mô tả chi tiết",
    "category": "work|study|personal|health",
    "priority": "high|medium|low",
    "deadline": "2026-06-25T14:00:00"
  }
]
4. Không giải thích, chỉ trả về JSON.
''';
}
```

### `generateSubtasksPrompt(taskName, taskDescription, quantity, customPrompt?)`

```dart
String generateSubtasksPrompt(
  String taskName,
  String taskDescription,
  int quantity,
  String? customPrompt,
) {
  return '''
Nhiệm vụ: "$taskName"
Mô tả: "$taskDescription"
${customPrompt != null ? 'Yêu cầu thêm: $customPrompt' : ''}

Hãy chia nhỏ thành $quantity bước con (subtasks) hợp lý.
Trả về JSON array:
[
  { "name": "Bước 1: ..." },
  { "name": "Bước 2: ..." }
]

Chỉ trả về JSON, không giải thích.
''';
}
```

---

## 2.2 LỚP GEMINI — `lib/services/gemini_service.dart`

### `generateTasks(prompt, quantity)`

```dart
Future<List<TaskModel>> generateTasks(String userPrompt, int quantity) async {
  // 1. Build prompt
  final prompt = TaskPrompts.generateTasksPrompt(quantity, userPrompt);

  // 2. Gọi API với retry
  String responseText;
  try {
    responseText = await _callGeminiWithRetry(prompt, maxTokens: 3072);
  } catch (e) {
    // Fallback: trả về danh sách task mẫu
    return _generateFallbackTasks(quantity);
  }

  // 3. Parse JSON
  try {
    final jsonText = _stripCodeFence(responseText);
    final List<dynamic> jsonList = jsonDecode(jsonText);
    return jsonList.map((item) => _parseTaskFromJson(item)).toList();
  } catch (e) {
    // Parse lỗi → fallback
    return _generateFallbackTasks(quantity);
  }
}
```

### `_stripCodeFence()` — loại bỏ markdown
```dart
String _stripCodeFence(String text) {
  return text
    .replaceFirst(RegExp(r'^```json\s*'), '')
    .replaceFirst(RegExp(r'^```\s*'), '')
    .replaceFirst(RegExp(r'```\s*$'), '')
    .trim();
}
```

### `_parseTaskFromJson()` — parse 1 task

```dart
TaskModel _parseTaskFromJson(Map<String, dynamic> item) {
  // 1. Validate name
  final name = (item['name'] as String?)?.trim() ?? '';
  if (name.isEmpty) throw FormatException('Empty name');

  // 2. Parse deadline
  DateTime? deadline;
  final deadlineStr = item['deadline'] as String?;
  if (deadlineStr != null) {
    try {
      deadline = DateTime.parse(deadlineStr);
      final now = DateTime.now();
      // Validate: deadline > now + 1h và < now + 30 days
      if (deadline.isBefore(now.add(const Duration(hours: 1))) ||
          deadline.isAfter(now.add(const Duration(days: 30)))) {
        deadline = null; // Bỏ qua deadline không hợp lệ
      }
    } catch (_) {
      deadline = null;
    }
  }

  // 3. Map category string → enum
  TaskCategory category;
  switch ((item['category'] as String?)?.toLowerCase()) {
    case 'study': category = TaskCategory.study; break;
    case 'work': category = TaskCategory.work; break;
    case 'health': category = TaskCategory.health; break;
    default: category = TaskCategory.personal;
  }

  // 4. Map priority string → enum
  TaskPriority priority;
  switch ((item['priority'] as String?)?.toLowerCase()) {
    case 'high': priority = TaskPriority.high; break;
    case 'low': priority = TaskPriority.low; break;
    default: priority = TaskPriority.medium;
  }

  return TaskModel(
    id: 'ai_${DateTime.now().millisecondsSinceEpoch}_${_randomId()}',
    name: name,
    description: (item['description'] as String?) ?? '',
    category: category,
    priority: priority,
    deadline: deadline,
    status: TaskStatus.todo,
    isCompleted: false,
    createdAt: DateTime.now(),
  );
}
```

### `_generateFallbackTasks(n)` — khi API hoàn toàn thất bại

```dart
List<TaskModel> _generateFallbackTasks(int n) {
  final fallbackNames = [
    'Task 1',
    'Task 2',
    'Task 3',
    'Task 4',
    'Task 5',
    'Task 6',
    'Task 7',
    'Task 8',
    'Task 9',
    'Task 10',
  ];
  return List.generate(n, (i) {
    return TaskModel(
      id: 'ai_fallback_${DateTime.now().millisecondsSinceEpoch}_$i',
      name: fallbackNames[i % 10],
      description: 'Task được tạo tự động',
      category: TaskCategory.work,
      priority: TaskPriority.medium,
      deadline: DateTime.now().add(Duration(days: i + 1)),
      status: TaskStatus.todo,
      isCompleted: false,
      createdAt: DateTime.now(),
    );
  });
}
```

### `_callGeminiWithRetry()` — retry logic

```dart
Future<String> _callGeminiWithRetry(String prompt, {int maxTokens = 3072}) async {
  for (int attempt = 0; attempt < 3; attempt++) {
    try {
      final response = await _postToGemini(prompt, maxTokens);
      return _stripCodeFence(response);
    } on GeminiException catch (e) {
      if (e.isRateLimit || e.isAuthError) rethrow;
      if (attempt == 2) rethrow;
    }
    await Future.delayed(Duration(seconds: attempt == 0 ? 3 : 8));
  }
  throw Exception('Max retries exceeded');
}
```

---

## 2.3 DIALOG CHÍNH — `lib/widgets/ai_task_dialog.dart`

### Widget hierarchy (3 lớp lồng nhau)

```
AiTaskDialog                          [Lớp 1: nhập prompt]
  ├─ TextField: user prompt
  ├─ Slider/TextField: số lượng (1-10)
  └─ Nút "Tạo task"
        └─ _generate()

AiTaskPreviewDialog                   [Lớp 2: chọn task]
  ├─ Danh sách TaskCard với checkbox
  ├─ Nút Select All / Deselect All
  ├─ Nút Edit (mở _AiTaskEditDialog)
  └─ Nút "Thêm vào danh sách"
        └─ _accept()

_AiTaskEditDialog                     [Lớp 3: chỉnh sửa 1 task]
  ├─ TextField: tên task
  ├─ TextField: mô tả
  ├─ Dropdown: category
  ├─ Dropdown: priority
  ├─ DatePicker + TimePicker: deadline
  ├─ Subtask list (add/remove)
  └─ Nút "Lưu"
```

### `AiTaskDialog` — Lớp 1

```dart
class AiTaskDialog extends StatefulWidget {
  final void Function(List<TaskModel> tasks) onAccept;

  const AiTaskDialog({super.key, required this.onAccept});
  // ...
}

class _AiTaskDialogState extends State<AiTaskDialog> {
  String _prompt = '';
  int _quantity = 5;
  bool _isGenerating = false;
  String? _error;
  int _retryCountdown = 5;
  bool _isServerError = false;

  Future<void> _generate() async {
    // 1. Validate
    if (_prompt.trim().length < 3) {
      setState(() => _error = 'Vui lòng nhập mô tả (ít nhất 3 ký tự)');
      return;
    }

    // 2. Set loading
    setState(() {
      _isGenerating = true;
      _error = null;
    });

    // 3. Gọi Gemini
    try {
      final tasks = await GeminiService.instance
          .generateTasks(_prompt, _quantity);

      if (!mounted) return;

      // 4. Mở preview dialog
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AiTaskPreviewDialog(
            tasks: tasks,
            onAccept: (selected) {
              Navigator.pop(context); // Đóng preview
              Navigator.pop(context); // Đóng main dialog
              widget.onAccept(selected);
            },
          ),
        ),
      );
    } on GeminiException catch (e) {
      if (e.isRateLimit) {
        setState(() => _error = 'Đã vượt giới hạn API. Vui lòng đợi vài phút.');
      } else if (e.isAuthError) {
        setState(() => _error = 'Lỗi xác thực API. Kiểm tra API key.');
      } else {
        setState(() {
          _isServerError = true;
          _retryCountdown = 5;
          _error = 'Lỗi server. Tự động thử lại sau $_retryCountdown giây...';
        });
        _startRetryCountdown();
      }
    } catch (e) {
      setState(() => _error = 'Đã xảy ra lỗi: $e');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  void _startRetryCountdown() {
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isServerError) {
        timer.cancel();
        return;
      }
      setState(() {
        _retryCountdown--;
        _error = 'Lỗi server. Tự động thử lại sau $_retryCountdown giây...';
      });
      if (_retryCountdown <= 0) {
        timer.cancel();
        _retry();
      }
    });
  }
}
```

### `AiTaskPreviewDialog` — Lớp 2

```dart
class AiTaskPreviewDialog extends StatefulWidget {
  final List<TaskModel> tasks;
  final void Function(List<TaskModel>) onAccept;

  const AiTaskPreviewDialog({
    super.key,
    required this.tasks,
    required this.onAccept,
  });
}

class _AiTaskPreviewDialogState extends State<AiTaskPreviewDialog> {
  late List<TaskModel> _tasks;  // Mutable copy
  final Set<String> _selectedIds = {};

  void _toggleSelect(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAll() => setState(() {
    _selectedIds.addAll(_tasks.map((t) => t.id));
  });

  void _deselectAll() => setState(() => _selectedIds.clear());

  void _editTask(int index) {
    showDialog(
      context: context,
      builder: (_) => _AiTaskEditDialog(
        task: _tasks[index],
        onSave: (updated) {
          setState(() => _tasks[index] = updated);
        },
      ),
    );
  }

  void _accept() {
    // Lọc chỉ những task được chọn
    final selected = _tasks
        .where((t) => _selectedIds.contains(t.id))
        .toList();

    // Tạo ID mới (vì AI tạo temp ID)
    final accepted = selected.asMap().entries.map((e) {
      return e.value.copyWith(
        id: 'task_${DateTime.now().millisecondsSinceEpoch}_${e.key}',
      );
    }).toList();

    widget.onAccept(accepted);
  }
}
```

### `_AiTaskEditDialog` — Lớp 3 (chỉnh sửa 1 task)

```dart
class _AiTaskEditDialog extends StatefulWidget {
  final TaskModel task;
  final void Function(TaskModel) onSave;

  const _AiTaskEditDialog({required this.task, required this.onSave});
}

class __AiTaskEditDialogState extends State<_AiTaskEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TaskCategory _category;
  late TaskPriority _priority;
  DateTime? _deadline;

  void _save() {
    if (_nameController.text.trim().length < 3) return;
    final updated = widget.task.copyWith(
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      category: _category,
      priority: _priority,
      deadline: _deadline,
    );
    widget.onSave(updated);
    Navigator.pop(context);
  }
}
```

---

## 2.4 LƯU VÀO DATABASE — `HomeScreen`

### `AiTaskDialog` callback
```dart
_showAiTaskDialog() {
  showDialog(
    context: context,
    builder: (_) => AiTaskDialog(
      onAccept: (tasks) {
        _addTasks(tasks);  // Batch insert
      },
    ),
  );
}
```

### `_addTasks(List<TaskModel>)` — batch insert
```dart
void _addTasks(List<TaskModel> tasks) async {
  try {
    for (final task in tasks) {
      await DatabaseService.instance.insertTask(task, _currentUser!.id);
    }
    await _loadData();  // Reload toàn bộ task list
    _snackBar('Đã thêm ${tasks.length} task!');
  } catch (e) {
    _snackBar('Lỗi khi thêm task: $e');
  }
}
```

---

## 3. LUỒNG TẠO SUBTASK BẰNG AI

```
User xem task detail → TaskDetailDialog
  └─ Nút "Tạo subtask bằng AI"
        └─ _showAiSubtaskDialog()
              │
              ├─ User nhập: số lượng (1-10) + prompt tùy chọn
              └─ GeminiService.generateSubtasks(name, desc, qty, customPrompt)
                    ├─ POST Gemini API
                    └─ Trả về: List<String> (tên subtask)
                          │
                          └─ _AiSubtaskPreviewDialog
                                ├─ Checkbox list
                                └─ onAccept: thêm subtask vào task
                                      └─ DatabaseService.updateTask(updated)
```

---

## 4. BẢNG TÓM TẮT CÁC HÀM

| Hàm | File | Mô tả |
|---|---|---|
| `generateTasksPrompt(qty, prompt)` | `task_prompts.dart` | Tạo prompt cho task generation |
| `generateSubtasksPrompt(name, desc, qty, prompt)` | `task_prompts.dart` | Tạo prompt cho subtask |
| `generateTasks(prompt, qty)` | `gemini_service.dart` | Gọi API + parse + fallback |
| `_callGeminiWithRetry(prompt, maxTokens)` | `gemini_service.dart` | POST Gemini với retry |
| `_stripCodeFence(text)` | `gemini_service.dart` | Loại markdown code fence |
| `_parseTaskFromJson(item)` | `gemini_service.dart` | Parse 1 JSON object → TaskModel |
| `_generateFallbackTasks(n)` | `gemini_service.dart` | Tạo task mẫu khi API lỗi |
| `generateSubtasks(name, desc, qty, customPrompt)` | `gemini_service.dart` | Tạo subtask bằng AI |
| `AiTaskDialog._generate()` | `ai_task_dialog.dart` | Trigger AI generation |
| `AiTaskDialog._startRetryCountdown()` | `ai_task_dialog.dart` | Auto-retry countdown |
| `AiTaskPreviewDialog._accept()` | `ai_task_dialog.dart` | Generate IDs + callback |
| `_AiTaskEditDialog._save()` | `ai_task_dialog.dart` | Cập nhật task + pop |
| `_addTasks(tasks)` | `home_screen.dart` | Batch insert vào DB |
| `_showAiTaskDialog()` | `home_screen.dart` | Mở dialog |
| `_showAiSubtaskDialog()` | `task_detail_dialog.dart` | Mở dialog subtask |

---

## 5. CÁC TRƯỜNG HỢP XỬ LÝ LỖI

| Trường hợp | Xử lý |
|---|---|
| API 429 (Rate Limit) | Hiển thị thông báo "Vượt giới hạn API", KHÔNG retry |
| API 403 (Auth Error) | Hiển thị "Lỗi xác thực API", KHÔNG retry |
| API 500/503 (Server Error) | Auto-retry 3 lần (3s, 8s) |
| Network Error | Auto-retry 3 lần (3s, 8s) |
| JSON parse error | Auto-retry 3 lần (3s, 8s) |
| Tất cả đều thất bại | Tạo `{n}` task mẫu tên "Task 1", "Task 2"... |
| Name empty | Bỏ qua task đó trong kết quả |
| Deadline invalid | Bỏ qua deadline của task đó |
| Prompt < 3 ký tự | Validate lỗi, không gọi API |
