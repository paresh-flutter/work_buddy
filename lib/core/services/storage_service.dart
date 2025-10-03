import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _authBoxName = 'auth_box';
  static const String _userBoxName = 'user_box';
  static const String _attendanceBoxName = 'attendance_box';
  static const String _leaveBoxName = 'leave_box';
  static const String _projectBoxName = 'project_box';
  static const String _taskBoxName = 'task_box';
  static const String _settingsBoxName = 'settings_box';

  // Auth related keys
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _userRoleKey = 'user_role';

  late SharedPreferences _prefs;
  late Box _authBox;
  late Box _userBox;
  late Box _attendanceBox;
  late Box _leaveBox;
  late Box _projectBox;
  late Box _taskBox;
  late Box _settingsBox;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    // Initialize Hive boxes
    _authBox = await Hive.openBox(_authBoxName);
    _userBox = await Hive.openBox(_userBoxName);
    _attendanceBox = await Hive.openBox(_attendanceBoxName);
    _leaveBox = await Hive.openBox(_leaveBoxName);
    _projectBox = await Hive.openBox(_projectBoxName);
    _taskBox = await Hive.openBox(_taskBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
  }

  // Auth methods
  Future<void> saveAuthToken(String token) async {
    await _prefs.setString(_tokenKey, token);
  }

  String? getAuthToken() {
    return _prefs.getString(_tokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await _prefs.setString(_refreshTokenKey, token);
  }

  String? getRefreshToken() {
    return _prefs.getString(_refreshTokenKey);
  }

  Future<void> saveUserId(String userId) async {
    await _prefs.setString(_userIdKey, userId);
  }

  String? getUserId() {
    return _prefs.getString(_userIdKey);
  }

  Future<void> saveUserRole(String role) async {
    await _prefs.setString(_userRoleKey, role);
  }

  String? getUserRole() {
    return _prefs.getString(_userRoleKey);
  }

  Future<void> clearAuthData() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_refreshTokenKey);
    await _prefs.remove(_userIdKey);
    await _prefs.remove(_userRoleKey);
  }

  // Generic Hive operations
  Box get authBox => _authBox;
  Box get userBox => _userBox;
  Box get attendanceBox => _attendanceBox;
  Box get leaveBox => _leaveBox;
  Box get projectBox => _projectBox;
  Box get taskBox => _taskBox;
  Box get settingsBox => _settingsBox;

  // Generic save/get methods
  Future<void> saveData(String boxName, String key, dynamic value) async {
    final box = _getBox(boxName);
    await box.put(key, value);
  }

  T? getData<T>(String boxName, String key) {
    final box = _getBox(boxName);
    return box.get(key) as T?;
  }

  Future<void> deleteData(String boxName, String key) async {
    final box = _getBox(boxName);
    await box.delete(key);
  }

  Future<void> clearBox(String boxName) async {
    final box = _getBox(boxName);
    await box.clear();
  }

  Box _getBox(String boxName) {
    switch (boxName) {
      case _authBoxName:
        return _authBox;
      case _userBoxName:
        return _userBox;
      case _attendanceBoxName:
        return _attendanceBox;
      case _leaveBoxName:
        return _leaveBox;
      case _projectBoxName:
        return _projectBox;
      case _taskBoxName:
        return _taskBox;
      case _settingsBoxName:
        return _settingsBox;
      default:
        throw Exception('Box $boxName not found');
    }
  }

  // Settings methods
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  T? getSetting<T>(String key) {
    return _settingsBox.get(key) as T?;
  }

  // Theme settings
  Future<void> saveThemeMode(String themeMode) async {
    await saveSetting('theme_mode', themeMode);
  }

  String getThemeMode() {
    return getSetting<String>('theme_mode') ?? 'system';
  }

  // Notification settings
  Future<void> saveNotificationSettings(Map<String, bool> settings) async {
    await saveSetting('notification_settings', settings);
  }

  Map<String, bool> getNotificationSettings() {
    return getSetting<Map<String, bool>>('notification_settings') ?? {
      'task_reminders': true,
      'leave_updates': true,
      'attendance_reminders': true,
      'project_updates': true,
      'chat_messages': true,
    };
  }
}
