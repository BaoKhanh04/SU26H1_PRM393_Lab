# Database Service — SQLite & Data Persistence

Tài liệu giải thích chi tiết cách `sqflite` được sử dụng trong project **AI Task Manager**, bao gồm schema, luồng hoạt động, và cách dữ liệu di chuyển qua các tầng.

---

## 1. SQLite & `sqflite` Là Gì?

### SQLite

SQLite là một database engine nhẹ, embedded, lưu trữ toàn bộ dữ liệu trong **một file `.db`** trên thiết bị. Khác với MySQL/PostgreSQL (server-based), SQLite không cần server riêng — database nằm ngay trong app.

**Đặc điểm:**

| Thuộc tính | Giá trị |
|---|---|
| Kiểu | Embedded / serverless |
| Dữ liệu | Lưu trong 1 file trên disk |
| Ngôn ngữ truy vấn | SQL chuẩn |
| Phù hợp | Mobile apps, offline-first |

### `sqflite`

`sqflite` là plugin Flutter/Dart wrap thư viện SQLite gốc. Nó cung cấp API Dart để thực thi SQL queries.

```dart
import 'package:sqflite/sqflite.dart';

// Mở database
final db = await openDatabase('my_app.db');

// INSERT
await db.insert('users', {'username': 'khanh', 'email': 'khanh@mail.com'});

// SELECT
final results = await db.query('users', where: 'username = ?', whereArgs: ['khanh']);

// UPDATE
await db.update('users', {'email': 'new@mail.com'}, where: 'id = ?', whereArgs: ['1']);

// DELETE
await db.delete('users', where: 'id = ?', whereArgs: ['1']);
```

---

## 2. Database Schema — 3 Bảng Chính

### 2.1 Bảng `users`

```sql
CREATE TABLE users (
  id          TEXT PRIMARY KEY,   -- UUID v4, đảm bảo unique
  username    TEXT UNIQUE NOT NULL,
  email       TEXT UNIQUE NOT NULL,
  password    TEXT NOT NULL,
  avatar      TEXT NOT NULL,      -- 'avatar_1' → 'avatar_6'
  createdAt   TEXT NOT NULL,      -- ISO 8601 string
  focusTime   INTEGER NOT NULL DEFAULT 0  -- tổng phút Pomodoro
)
```

### 2.2 Bảng `tasks`

```sql
CREATE TABLE tasks (
  id              TEXT PRIMARY KEY,
  userId          TEXT NOT NULL,           -- FK → users.id
  title           TEXT NOT NULL,
  description     TEXT NOT NULL,
  category        TEXT NOT NULL,           -- Study | Work | Personal | Health
  priority        TEXT NOT NULL,           -- high | medium | low
  deadline        TEXT,                    -- ISO 8601 | NULL
  status          TEXT NOT NULL,           -- todo | done
  isCompleted     INTEGER NOT NULL,        -- 0 | 1 (SQLite không có BOOLEAN)
  createdAt       TEXT NOT NULL,
  reminderMinutes INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
)
```

### 2.3 Bảng `subtasks`

```sql
CREATE TABLE subtasks (
  id          TEXT PRIMARY KEY,
  taskId      TEXT NOT NULL,     -- FK → tasks.id
  title       TEXT NOT NULL,
  isCompleted INTEGER NOT NULL,   -- 0 | 1
  FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
)
```

### 2.4 Quan hệ giữa các bảng

```
users (1) ────< tasks (N)
   │
   └─── ON DELETE CASCADE: xóa user → xóa hết tasks của user đó

tasks (1) ────< subtasks (N)
   │
   └─── ON DELETE CASCADE: xóa task → xóa hết subtasks của task đó
```

---

## 3. Kiến trúc `DatabaseService`

### 3.1 Singleton Pattern

```dart
class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();  // private constructor

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todo_app.db');
    return _database!;
  }
}
```

- `instance` là **static final** — chỉ có một对象 duy nhất trong toàn bộ app
- `database` là **lazy getter** — database chỉ được mở khi lần đầu truy cập
- Database được **cache trong memory** (`_database`) sau khi mở lần đầu

**Ưu điểm:**
- Toàn bộ app dùng chung một database connection
- Không tạo connection mới mỗi lần query
- Connection pool được quản lý tự động bởi `sqflite`

### 3.2 Khởi tạo Database (`_initDB`)

```dart
Future<Database> _initDB(String filePath) async {
  // 1. Lấy đường dẫn thư mục database của app
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, filePath);  // e.g. /data/user/0/com.example.app/databases/todo_app.db

  // 2. Mở database, gọi _createDB nếu file chưa tồn tại
  final db = await openDatabase(
    path,
    version: 1,
    onCreate: _createDB,
  );

  // 3. Kiểm tra schema có hợp lệ không
  // (phòng trường hợp app update mà schema thay đổi)
  if (!await _isSchemaValid(db)) {
    await db.close();
    await deleteDatabase(path);       // xóa DB cũ
    return await openDatabase(       // tạo lại DB mới
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  return db;
}
```

### 3.3 Schema Validation (`_isSchemaValid`)

Trước khi mở database, app kiểm tra xem các bảng đã đúng schema chưa:

```dart
Future<bool> _isSchemaValid(Database db) async {
  final cols = await db.rawQuery('PRAGMA table_info(users)');
  final names = cols.map((c) => c['name'] as String).toSet();
  const required = {'id', 'username', 'email', 'password', 'avatar', 'createdAt', 'focusTime'};
  return required.every(names.contains);  // true = schema OK
}
```

**Tại sao cần validation?** Khi app được update lên version mới có schema khác, file `.db` cũ vẫn còn — nếu không kiểm tra, app sẽ crash khi đọc dữ liệu.

---

## 4. Luồng Hoạt Động Chi Tiết

### 4.1 Tạo tài khoản (Register)

```
LoginScreen._submit() [register mode]
  └─ AuthService.register(username, email, password)
       ├─ DatabaseService.getUserByUsername(username)  ← kiểm tra trùng
       ├─ DatabaseService.getUserByEmail(email)          ← kiểm tra trùng
       ├─ UserModel(id: UUID v4, username, email, avatar: 'avatar_1', ...)
       └─ DatabaseService.insertUser(user, passwordHashed)
            └─ db.insert('users', user.toMap())  ← lưu vào SQLite
```

### 4.2 Đăng nhập (Login)

```
LoginScreen._submit() [login mode]
  └─ AuthService.login(usernameOrEmail, password)
       ├─ DatabaseService.getUserByUsernameOrEmail(usernameOrEmail)
       │    └─ db.query('users', where: 'username = ? OR email = ?', ...)
       ├─ DatabaseService.verifyPassword(userId, password)
       │    └─ db.query('users', columns: ['password'], where: 'id = ?', ...)
       └─ SharedPreferences: lưu userId vào 'current_user_id'
```

### 4.3 Tạo Task mới

```
HomeScreen._addTask(task)
  └─ DatabaseService.insertTask(task, userId)
       ├─ db.insert('tasks', task.toMap(userId))          ← lưu task chính
       └─ for each subtask:
            db.insert('subtasks', subtask.toMap(task.id))  ← lưu subtasks
  └─ HomeScreen._loadData()  ← reload danh sách task
       └─ DatabaseService.getTasksForUser(userId)
```

### 4.4 Cập nhật Task

```
HomeScreen._editTask(task) → EditTaskDialog → onSave(updated)
  └─ DatabaseService.updateTask(updated)
       ├─ db.query('tasks', columns: ['userId'], where: 'id = ?', ...)  ← lấy userId
       ├─ db.update('tasks', updated.toMap(userId), where: 'id = ?', ...)
       ├─ db.delete('subtasks', where: 'taskId = ?', ...)  ← xóa subtasks cũ
       └─ for each subtask mới:
            db.insert('subtasks', subtask.toMap(task.id))  ← chèn subtasks mới
  └─ HomeScreen._loadData()  ← reload
```

### 4.5 Xóa Task

```
HomeScreen._deleteTask(task)
  └─ DatabaseService.deleteTask(taskId)
       └─ db.delete('tasks', where: 'id = ?', ...)
            → CASCADE: SQLite tự động xóa hết subtasks liên quan
  └─ HomeScreen._loadData()
```

**Tại sao không cần xóa subtasks thủ công?**
→ `ON DELETE CASCADE` trong schema đã khai báo rõ: khi xóa task, tất cả subtasks của nó được tự động xóa theo.

### 4.6 Toggle Task (To Do ↔ Done)

```
HomeScreen._toggleTask(task)
  └─ final updated = task.copyWith(
       isCompleted: !task.isCompleted,
       status: !task.isCompleted ? TaskStatus.done : TaskStatus.todo,
     )
  └─ DatabaseService.updateTask(updated)  ← persist trạng thái mới
  └─ HomeScreen._loadData()
```

---

## 5. Đọc Task cho User (`getTasksForUser`)

Đây là method phức tạp nhất, thực hiện **JOIN thủ công**:

```dart
Future<List<TaskModel>> getTasksForUser(String userId) async {
  final db = await instance.database;

  // Bước 1: Lấy tất cả tasks của user
  final taskMaps = await db.query(
    'tasks',
    where: 'userId = ?',
    whereArgs: [userId],
  );

  final List<TaskModel> tasks = [];
  for (final map in taskMaps) {
    final taskId = map['id'] as String;

    // Bước 2: Với mỗi task, lấy subtasks tương ứng
    final subMaps = await db.query(
      'subtasks',
      where: 'taskId = ?',
      whereArgs: [taskId],
    );
    final subtasks = subMaps.map((sm) => SubTaskModel.fromMap(sm)).toList();

    // Bước 3: Ghép subtasks vào task → trả về model hoàn chỉnh
    tasks.add(TaskModel.fromMap(map, subtasks: subtasks));
  }

  return tasks;
}
```

**Sơ đồ:**
```
db.query('tasks', userId='u1')
  ├─ Task A (id='t1')
  │    └─ db.query('subtasks', taskId='t1')
  │         ├─ Subtask A1
  │         └─ Subtask A2
  ├─ Task B (id='t2')
  │    └─ db.query('subtasks', taskId='t2')
  │         └─ Subtask B1
  └─ Task C (id='t3')   ← no subtasks
```

---

## 6. Multi-Platform Support — Web Fallback

### Vấn đề

`sqflite` chỉ hoạt động trên **Android/iOS/macOS/Windows/Linux**. Nó không chạy được trên **Web**.

### Giải pháp

`DatabaseService` kiểm tra platform tại mỗi method:

```dart
import 'package:flutter/foundation.dart' show kIsWeb;

Future<int> insertUser(UserModel user, String password) async {
  if (kIsWeb) {
    // Lưu vào in-memory list
    _webUsers.add(user.toMap()..['password'] = password);
    await _saveWebData();  // serialize → SharedPreferences
    return 1;
  }
  // Native: dùng SQLite bình thường
  final db = await instance.database;
  return await db.insert('users', user.toMap()..['password'] = password);
}
```

### Web Data Persistence

Trên web, dữ liệu được lưu vào `SharedPreferences` dưới dạng JSON:

```dart
static Future<void> _saveWebData() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('web_users', jsonEncode(_webUsers));
  await prefs.setString('web_tasks', jsonEncode(_webTasks));
  await prefs.setString('web_subtasks', jsonEncode(_webSubtasks));
}
```

**Ưu điểm:**
- Không cần server-side database
- Dữ liệu tồn tại giữa các lần reload trang (SharedPreferences web)
- Logic query đồng nhất với phiên bản native

**Nhược điểm:**
- Giới hạn bởi SharedPreferences (không query phức tạp, giới hạn size)
- Không có cascade delete tự động → phải xóa thủ công trong `_webSubtasks`

---

## 7. Sơ Đồ Tổng Quan Luồng Dữ Liệu

```
┌─────────────────────────────────────────────────────────┐
│                      UI Layer                            │
│  LoginScreen, HomeScreen, TaskManagerScreen, ...        │
└──────────────────────┬──────────────────────────────────┘
                       │ gọi method
                       ▼
┌─────────────────────────────────────────────────────────┐
│                 Service Layer                            │
│  AuthService, GeminiService, LocationService,           │
│  WeatherService, BackupCache                             │
└──────────────────────┬──────────────────────────────────┘
                       │ CRUD operations
                       ▼
┌─────────────────────────────────────────────────────────┐
│              Database Layer (SQLite)                     │
│                                                          │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐         │
│  │  users   │──< │  tasks   │──< │ subtasks │         │
│  │          │    │          │    │          │         │
│  │ id (PK)  │    │ id (PK)  │    │ id (PK)  │         │
│  │ username │    │ userId(FK)   │ taskId(FK)│         │
│  │ email    │    │ title    │    │ title    │         │
│  │ password │    │ category │    │ done     │         │
│  │ avatar   │    │ priority │    └──────────┘         │
│  │ focusTime│    │ deadline │                           │
│  │ createdAt│    │ status   │    ON DELETE CASCADE     │
│  └──────────┘    │ isDone   │    ON DELETE CASCADE     │
│                  │ createdAt│                           │
│                  │ reminder │                           │
│                  └──────────┘                           │
│                                                          │
│  File: /data/user/0/com.example.app/databases/todo_app.db
└─────────────────────────────────────────────────────────┘
                       ▲
                       │ fallback khi SQLite thất bại
┌─────────────────────────────────────────────────────────┐
│              SharedPreferences (JSON backup)              │
│  'backup_tasks', 'backup_users', 'backup_subtasks'      │
└─────────────────────────────────────────────────────────┘
```

---

## 8. Bảng Tổng Hợp Các Method CRUD

### Users

| Method | Thao tác | SQL |
|---|---|---|
| `insertUser` | Tạo user mới | `INSERT INTO users` |
| `getUserById` | Lấy user theo ID | `SELECT ... WHERE id = ?` |
| `getUserByUsername` | Kiểm tra trùng username | `SELECT ... WHERE username = ?` |
| `getUserByEmail` | Kiểm tra trùng email | `SELECT ... WHERE email = ?` |
| `getUserByUsernameOrEmail` | Login lookup | `SELECT ... WHERE username = ? OR email = ?` |
| `verifyPassword` | Kiểm tra mật khẩu | `SELECT password WHERE id = ?` |
| `updatePassword` | Đổi mật khẩu | `UPDATE users SET password = ?` |
| `updateUserProfile` | Cập nhật username/email/avatar | `UPDATE users SET ...` |
| `updateUserFocusTime` | Cộng phút Pomodoro | `UPDATE users SET focusTime = focusTime + ?` |
| `getUserFocusTime` | Đọc tổng phút Pomodoro | `SELECT focusTime WHERE id = ?` |

### Tasks

| Method | Thao tác | SQL |
|---|---|---|
| `insertTask` | Tạo task + subtasks | `INSERT INTO tasks` + N × `INSERT INTO subtasks` |
| `getTasksForUser` | Lấy tất cả tasks + subtasks của user | `SELECT tasks` + N × `SELECT subtasks` |
| `updateTask` | Cập nhật task + replace subtasks | `UPDATE tasks` + `DELETE subtasks` + N × `INSERT subtasks` |
| `deleteTask` | Xóa task (CASCADE subtasks) | `DELETE FROM tasks` |

---

## 9. Tóm Tắt Vai Trò Của `sqflite` Trong Project

`sqflite` đóng vai trò **primary persistent storage** — nơi lưu trữ tất cả dữ liệu quan trọng của app:

| Dữ liệu | Tại sao dùng SQLite |
|---|---|
| Tài khoản người dùng | Cần lưu permanent, truy vấn theo username/email |
| Tasks & Subtasks | Cần quan hệ phân cấp, cascade delete, truy vấn theo user |
| Focus time Pomodoro | Cần cộng dồn số, truy vấn theo user |
| Backup khi SQLite lỗi | `BackupCache` ghi JSON vào SharedPreferences |

Dữ liệu **không** lưu vào SQLite: weather cache, location cache, AI advice cache, login session (dùng SharedPreferences — xem `docs/architecture.md`).
