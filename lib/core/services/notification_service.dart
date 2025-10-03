import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../main.dart';

class NotificationService {
  static const String _channelId = 'work_buddy_channel';
  static const String _channelName = 'Work Buddy Notifications';
  static const String _channelDescription = 'Notifications for Work Buddy app';

  Future<void> init() async {
    await _requestPermissions();
    await _createNotificationChannel();
  }

  Future<void> _requestPermissions() async {
    await Permission.notification.request();
  }

  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.high,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      platformChannelSpecifics,
      payload: payload,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  // Specific notification methods for Work Buddy features
  Future<void> showTaskReminderNotification({
    required String taskTitle,
    required DateTime dueDate,
    required String taskId,
  }) async {
    await showNotification(
      id: taskId.hashCode,
      title: 'Task Reminder',
      body: 'Task "$taskTitle" is due on ${dueDate.toString().split(' ')[0]}',
      payload: 'task_$taskId',
    );
  }

  Future<void> showLeaveStatusNotification({
    required String leaveType,
    required String status,
    required String leaveId,
  }) async {
    await showNotification(
      id: leaveId.hashCode,
      title: 'Leave Status Update',
      body: 'Your $leaveType leave has been $status',
      payload: 'leave_$leaveId',
    );
  }

  Future<void> showAttendanceReminderNotification() async {
    await showNotification(
      id: 999,
      title: 'Attendance Reminder',
      body: 'Don\'t forget to check in for today!',
      payload: 'attendance_reminder',
    );
  }

  Future<void> showProjectUpdateNotification({
    required String projectName,
    required String updateMessage,
    required String projectId,
  }) async {
    await showNotification(
      id: projectId.hashCode,
      title: 'Project Update: $projectName',
      body: updateMessage,
      payload: 'project_$projectId',
    );
  }

  Future<void> showChatMessageNotification({
    required String senderName,
    required String message,
    required String chatId,
  }) async {
    await showNotification(
      id: chatId.hashCode,
      title: 'New message from $senderName',
      body: message,
      payload: 'chat_$chatId',
    );
  }

  // Schedule recurring notifications
  Future<void> scheduleAttendanceReminder() async {
    // Schedule daily attendance reminder at 9:00 AM
    final now = DateTime.now();
    final scheduledDate = DateTime(
      now.year,
      now.month,
      now.day + 1,
      9,
      0,
    );

    await scheduleNotification(
      id: 1000,
      title: 'Daily Check-in Reminder',
      body: 'Time to check in for work!',
      scheduledDate: scheduledDate,
      payload: 'daily_checkin',
    );
  }

  Future<void> scheduleTaskDeadlineReminders({
    required String taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) async {
    // Schedule reminder 1 day before due date
    final oneDayBefore = dueDate.subtract(const Duration(days: 1));
    if (oneDayBefore.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: '${taskId}_1day'.hashCode,
        title: 'Task Due Tomorrow',
        body: 'Task "$taskTitle" is due tomorrow',
        scheduledDate: oneDayBefore,
        payload: 'task_reminder_$taskId',
      );
    }

    // Schedule reminder 1 hour before due date
    final oneHourBefore = dueDate.subtract(const Duration(hours: 1));
    if (oneHourBefore.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: '${taskId}_1hour'.hashCode,
        title: 'Task Due Soon',
        body: 'Task "$taskTitle" is due in 1 hour',
        scheduledDate: oneHourBefore,
        payload: 'task_reminder_$taskId',
      );
    }
  }
}
