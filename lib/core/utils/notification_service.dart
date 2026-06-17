import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../constants/app_constants.dart';

/// Centralized notification service for Momentum.
/// Handles initialization, scheduling, and cancellation of local notifications.
class NotificationService {
  NotificationService._();

  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize the notification plugin.
  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request Android 13+ notification permission
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Create notification channels
    await _createNotificationChannels();
  }

  /// Create Android notification channels.
  Future<void> _createNotificationChannels() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return;

    const habitChannel = AndroidNotificationChannel(
      AppConstants.habitChannelId,
      'Habit Reminders',
      description: 'Notifications for habit reminders',
      importance: Importance.high,
    );

    const focusChannel = AndroidNotificationChannel(
      AppConstants.focusChannelId,
      'Focus Timer',
      description: 'Notifications for focus timer events',
      importance: Importance.high,
    );

    const reminderChannel = AndroidNotificationChannel(
      AppConstants.reminderChannelId,
      'Reminders',
      description: 'Notifications for reminders',
      importance: Importance.max,
    );

    await androidPlugin.createNotificationChannel(habitChannel);
    await androidPlugin.createNotificationChannel(focusChannel);
    await androidPlugin.createNotificationChannel(reminderChannel);
  }

  /// Handle notification tap.
  void _onNotificationTapped(NotificationResponse response) {
    // Navigation handled via payload parsing
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// Show an immediate notification.
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String channelId = AppConstants.reminderChannelId,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      _getChannelName(channelId),
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    await _plugin.show(id, title, body, details, payload: payload);
  }

  /// Schedule a notification at a specific time.
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String channelId = AppConstants.reminderChannelId,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      _getChannelName(channelId),
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    await _plugin.schedule(
      id,
      title,
      body,
      scheduledTime,
      details,
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  /// Cancel a notification by ID.
  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }

  /// Cancel all notifications.
  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }

  String _getChannelName(String channelId) {
    switch (channelId) {
      case AppConstants.habitChannelId:
        return 'Habit Reminders';
      case AppConstants.focusChannelId:
        return 'Focus Timer';
      case AppConstants.reminderChannelId:
        return 'Reminders';
      default:
        return 'Momentum';
    }
  }
}
