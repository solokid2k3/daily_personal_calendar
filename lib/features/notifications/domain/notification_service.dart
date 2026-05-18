import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../tasks/domain/entities/task.dart';

/// Notification service for Linux desktop.
/// Uses Dart Timer for scheduling since Linux doesn't support native scheduling.
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final Map<String, Timer> _timers = {};
  bool _initialized = false;

  NotificationService._();

  Future<void> initialize() async {
    if (_initialized) return;

    final linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Open',
      defaultIcon: AssetsLinuxIcon('assets/icon.png'),
    );

    final initSettings = InitializationSettings(linux: linuxSettings);
    await _plugin.initialize(initSettings);
    _initialized = true;
    debugPrint('🔔 Notification service initialized');
  }

  /// Show an immediate notification.
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const details = NotificationDetails(
      linux: LinuxNotificationDetails(
        urgency: LinuxNotificationUrgency.normal,
      ),
    );
    await _plugin.show(id, title, body, details);
  }

  /// Schedule a timer-based notification for a task.
  void scheduleTaskNotification(Task task) {
    if (task.id == null || task.scheduledDate == null || task.scheduledTime == null) return;

    // Cancel existing timer for this task
    cancelTaskNotification(task.id!);

    // Parse scheduled time
    final parts = task.scheduledTime!.split(':');
    if (parts.length < 2) return;

    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;

    final scheduledDateTime = DateTime(
      task.scheduledDate!.year,
      task.scheduledDate!.month,
      task.scheduledDate!.day,
      hour,
      minute,
    ).subtract(Duration(minutes: task.notifyBefore));

    final now = DateTime.now();
    final diff = scheduledDateTime.difference(now);

    if (diff.isNegative) return; // Already passed

    _timers[task.id!] = Timer(diff, () {
      showNotification(
        id: task.id.hashCode,
        title: '⏰ ${task.title}',
        body: 'Starting in ${task.notifyBefore} minutes${task.description != null ? "\n${task.description}" : ""}',
      );
      _timers.remove(task.id!);
    });

    debugPrint('🔔 Scheduled notification for "${task.title}" at $scheduledDateTime');
  }

  /// Schedule notifications for multiple tasks.
  void scheduleAllNotifications(List<Task> tasks) {
    for (final task in tasks) {
      if (task.status != 'done' && task.status != 'cancelled') {
        scheduleTaskNotification(task);
      }
    }
  }

  /// Cancel a specific task notification.
  void cancelTaskNotification(String taskId) {
    _timers[taskId]?.cancel();
    _timers.remove(taskId);
  }

  /// Cancel all scheduled notifications.
  void cancelAll() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }

  /// Get count of pending notifications.
  int get pendingCount => _timers.length;
}
