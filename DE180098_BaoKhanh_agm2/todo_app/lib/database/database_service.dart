import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/models/user_model.dart';

/// Quản lý tất cả các thao tác dữ liệu với SQLite và SharedPreferences.
class DatabaseService {
  /// Instance duy nhất của DatabaseService.
  static final DatabaseService instance = DatabaseService._init();
  
  static Database? _database;

  static final List<Map<String, dynamic>> _webUsers = [];
  static final List<Map<String, dynamic>> _webTasks = [];
  static final List<Map<String, dynamic>> _webSubtasks = [];

  /// Tải dữ liệu từ SharedPreferences vào bộ nhớ tạm thời khi chạy trên Web.
  static Future<void> _loadWebData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final usersJson = prefs.getString('web_users') ?? '[]';
      final tasksJson = prefs.getString('web_tasks') ?? '[]';
      final subtasksJson = prefs.getString('web_subtasks') ?? '[]';

      _webUsers.clear();
      _webUsers.addAll(List<Map<String, dynamic>>.from(jsonDecode(usersJson)));
      
      _webTasks.clear();
      _webTasks.addAll(List<Map<String, dynamic>>.from(jsonDecode(tasksJson)));
      
      _webSubtasks.clear();
      _webSubtasks.addAll(List<Map<String, dynamic>>.from(jsonDecode(subtasksJson)));
    } catch (_) {}
  }

  /// Lưu dữ liệu từ bộ nhớ tạm thời vào SharedPreferences khi chạy trên Web.
  static Future<void> _saveWebData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString('web_users', jsonEncode(_webUsers));
      await prefs.setString('web_tasks', jsonEncode(_webTasks));
      await prefs.setString('web_subtasks', jsonEncode(_webSubtasks));
    } catch (_) {}
  }

  DatabaseService._init();

  /// Lấy kết nối cơ sở dữ liệu hiện tại, tự động khởi tạo nếu chưa tồn tại.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todo_app.db');
    return _database!;
  }

  /// Khởi tạo cơ sở dữ liệu SQLite cho ứng dụng.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    final db = await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );

    if (!await _isSchemaValid(db)) {
      await db.close();
      await deleteDatabase(path);
      return await openDatabase(
        path,
        version: 1,
        onCreate: _createDB,
      );
    }

    return db;
  }

  /// Kiểm tra tính hợp lệ của cấu trúc (schema) bảng users.
  Future<bool> _isSchemaValid(Database db) async {
    try {
      final cols = await db.rawQuery('PRAGMA table_info(users)');
      final names = cols.map((c) => c['name'] as String).toSet();
      const required = {'id', 'username', 'email', 'password', 'avatar', 'createdAt', 'focusTime'};
      return required.every(names.contains);
    } catch (_) {
      return false;
    }
  }

  /// Tạo các bảng dữ liệu ban đầu cho SQLite.
  Future<void> _createDB(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON');

    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        avatar TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        focusTime INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        priority TEXT NOT NULL,
        deadline TEXT,
        status TEXT NOT NULL,
        isCompleted INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        reminderMinutes INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE subtasks (
        id TEXT PRIMARY KEY,
        taskId TEXT NOT NULL,
        title TEXT NOT NULL,
        isCompleted INTEGER NOT NULL,
        FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
      )
    ''');
  }

  /// Thêm một người dùng mới vào cơ sở dữ liệu.
  Future<int> insertUser(UserModel user, String password) async {
    if (kIsWeb) {
      await _loadWebData();
      final map = user.toMap();
      map['password'] = password;
      map['focusTime'] = 0;
      _webUsers.add(map);
      await _saveWebData();
      return 1;
    }
    final db = await instance.database;
    final map = user.toMap();
    map['password'] = password;
    map['focusTime'] = 0;
    return await db.insert('users', map, conflictAlgorithm: ConflictAlgorithm.fail);
  }

  /// Tìm kiếm thông tin người dùng theo mã định danh (ID).
  Future<UserModel?> getUserById(String id) async {
    if (kIsWeb) {
      await _loadWebData();
      final match = _webUsers.firstWhere((u) => u['id'] == id, orElse: () => {});
      if (match.isNotEmpty) {
        return UserModel.fromMap(match);
      }
      return null;
    }
    final db = await instance.database;
    final maps = await db.query(
      'users',
      columns: ['id', 'username', 'email', 'avatar', 'createdAt'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  /// Tìm kiếm thông tin người dùng (bao gồm mật khẩu) theo tên tài khoản.
  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    if (kIsWeb) {
      await _loadWebData();
      final lower = username.toLowerCase();
      final match = _webUsers.firstWhere(
        (u) => u['username'].toString().toLowerCase() == lower,
        orElse: () => {},
      );
      return match.isNotEmpty ? match : null;
    }
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  /// Tìm kiếm thông tin người dùng (bao gồm mật khẩu) theo địa chỉ email.
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    if (kIsWeb) {
      await _loadWebData();
      final lower = email.toLowerCase();
      final match = _webUsers.firstWhere(
        (u) => u['email'].toString().toLowerCase() == lower,
        orElse: () => {},
      );
      return match.isNotEmpty ? match : null;
    }
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  /// Tìm kiếm thông tin người dùng theo tên tài khoản hoặc địa chỉ email.
  Future<Map<String, dynamic>?> getUserByUsernameOrEmail(String usernameOrEmail) async {
    if (kIsWeb) {
      await _loadWebData();
      final lower = usernameOrEmail.toLowerCase();
      final match = _webUsers.firstWhere(
        (u) => u['username'].toString().toLowerCase() == lower || u['email'].toString().toLowerCase() == lower,
        orElse: () => {},
      );
      return match.isNotEmpty ? match : null;
    }
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'username = ? OR email = ?',
      whereArgs: [usernameOrEmail, usernameOrEmail],
    );

    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  /// Cập nhật cộng dồn tổng thời gian tập trung (focus time) của người dùng.
  Future<int> updateUserFocusTime(String userId, int minutesAdded) async {
    if (kIsWeb) {
      await _loadWebData();
      for (final u in _webUsers) {
        if (u['id'] == userId) {
          u['focusTime'] = (u['focusTime'] as int? ?? 0) + minutesAdded;
          break;
        }
      }
      await _saveWebData();
      return 1;
    }
    final db = await instance.database;
    return await db.rawUpdate(
      'UPDATE users SET focusTime = focusTime + ? WHERE id = ?',
      [minutesAdded, userId],
    );
  }

  /// Lấy tổng thời gian tập trung của người dùng.
  Future<int> getUserFocusTime(String userId) async {
    if (kIsWeb) {
      await _loadWebData();
      final match = _webUsers.firstWhere((u) => u['id'] == userId, orElse: () => {});
      return match['focusTime'] as int? ?? 0;
    }
    final db = await instance.database;
    final maps = await db.query(
      'users',
      columns: ['focusTime'],
      where: 'id = ?',
      whereArgs: [userId],
    );
    if (maps.isNotEmpty) {
      return maps.first['focusTime'] as int? ?? 0;
    }
    return 0;
  }

  /// Cập nhật hình đại diện (avatar) của người dùng.
  Future<int> updateUserAvatar(String userId, String avatar) async {
    if (kIsWeb) {
      await _loadWebData();
      for (final u in _webUsers) {
        if (u['id'] == userId) {
          u['avatar'] = avatar;
          break;
        }
      }
      await _saveWebData();
      return 1;
    }
    final db = await instance.database;
    return await db.update(
      'users',
      {'avatar': avatar},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// Cập nhật mật khẩu mới cho người dùng.
  Future<int> updateUserPassword(String userId, String password) async {
    if (kIsWeb) {
      await _loadWebData();
      for (final u in _webUsers) {
        if (u['id'] == userId) {
          u['password'] = password;
          break;
        }
      }
      await _saveWebData();
      return 1;
    }
    final db = await instance.database;
    return await db.update(
      'users',
      {'password': password},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// Cập nhật các thông tin cơ bản trên hồ sơ (profile) của người dùng.
  Future<int> updateUserProfile(UserModel user) async {
    if (kIsWeb) {
      await _loadWebData();
      final idx = _webUsers.indexWhere((u) => u['id'] == user.id);
      if (idx == -1) return 0;
      _webUsers[idx]['username'] = user.username;
      _webUsers[idx]['email'] = user.email;
      _webUsers[idx]['avatar'] = user.avatar;
      await _saveWebData();
      return 1;
    }
    final db = await instance.database;
    return await db.update(
      'users',
      {
        'username': user.username,
        'email': user.email,
        'avatar': user.avatar,
      },
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// Kiểm tra mật khẩu của người dùng có chính xác hay không.
  Future<bool> verifyPassword(String userId, String password) async {
    if (kIsWeb) {
      await _loadWebData();
      final match = _webUsers.firstWhere((u) => u['id'] == userId, orElse: () => {});
      if (match.isEmpty) return false;
      return match['password'] == password;
    }
    final db = await instance.database;
    final maps = await db.query(
      'users',
      columns: ['password'],
      where: 'id = ?',
      whereArgs: [userId],
    );
    if (maps.isEmpty) return false;
    return (maps.first['password'] as String) == password;
  }

  /// Đổi mật khẩu mới cho người dùng.
  Future<int> updatePassword(String userId, String newPassword) async {
    if (kIsWeb) {
      await _loadWebData();
      final idx = _webUsers.indexWhere((u) => u['id'] == userId);
      if (idx == -1) return 0;
      _webUsers[idx]['password'] = newPassword;
      await _saveWebData();
      return 1;
    }
    final db = await instance.database;
    return await db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// Thêm một công việc mới (kèm các subtask của nó).
  Future<int> insertTask(TaskModel task, String userId) async {
    if (kIsWeb) {
      await _loadWebData();
      _webTasks.add(task.toMap(userId));
      for (final sub in task.subtasks) {
        _webSubtasks.add(sub.toMap(task.id));
      }
      await _saveWebData();
      return 1;
    }
    final db = await instance.database;
    final result = await db.insert('tasks', task.toMap(userId));
    for (final sub in task.subtasks) {
      await db.insert('subtasks', sub.toMap(task.id));
    }
    return result;
  }

  /// Lấy danh sách toàn bộ các công việc (kèm subtask) của người dùng.
  Future<List<TaskModel>> getTasksForUser(String userId) async {
    if (kIsWeb) {
      await _loadWebData();
      final userTasks = _webTasks.where((t) => t['userId'] == userId).toList();
      final List<TaskModel> tasks = [];
      for (final map in userTasks) {
        final taskId = map['id'] as String;
        final subs = _webSubtasks.where((s) => s['taskId'] == taskId).map((s) => SubTaskModel.fromMap(s)).toList();
        tasks.add(TaskModel.fromMap(map, subtasks: subs));
      }
      return tasks;
    }
    final db = await instance.database;
    final taskMaps = await db.query(
      'tasks',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    final List<TaskModel> tasks = [];
    for (final map in taskMaps) {
      final taskId = map['id'] as String;
      final subMaps = await db.query(
        'subtasks',
        where: 'taskId = ?',
        whereArgs: [taskId],
      );
      final subtasks = subMaps.map((sm) => SubTaskModel.fromMap(sm)).toList();
      tasks.add(TaskModel.fromMap(map, subtasks: subtasks));
    }
    return tasks;
  }

  /// Cập nhật thông tin chi tiết của một công việc và đồng bộ lại danh sách subtask.
  Future<int> updateTask(TaskModel task) async {
    if (kIsWeb) {
      await _loadWebData();
      final idx = _webTasks.indexWhere((t) => t['id'] == task.id);
      if (idx == -1) return 0;
      final userId = _webTasks[idx]['userId'] as String;
      _webTasks[idx] = task.toMap(userId);
      _webSubtasks.removeWhere((s) => s['taskId'] == task.id);
      for (final sub in task.subtasks) {
        _webSubtasks.add(sub.toMap(task.id));
      }
      await _saveWebData();
      return 1;
    }
    final db = await instance.database;
    final maps = await db.query('tasks', columns: ['userId'], where: 'id = ?', whereArgs: [task.id]);
    if (maps.isEmpty) return 0;
    final userId = maps.first['userId'] as String;

    final result = await db.update(
      'tasks',
      task.toMap(userId),
      where: 'id = ?',
      whereArgs: [task.id],
    );

    await db.delete('subtasks', where: 'taskId = ?', whereArgs: [task.id]);
    for (final sub in task.subtasks) {
      await db.insert('subtasks', sub.toMap(task.id));
    }

    return result;
  }

  /// Xóa một công việc khỏi cơ sở dữ liệu.
  Future<int> deleteTask(String taskId) async {
    if (kIsWeb) {
      await _loadWebData();
      _webTasks.removeWhere((t) => t['id'] == taskId);
      _webSubtasks.removeWhere((s) => s['taskId'] == taskId);
      await _saveWebData();
      return 1;
    }
    final db = await instance.database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }
}
