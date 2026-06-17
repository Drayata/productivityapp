import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/notification_service.dart';
import '../../../../main.dart';

final activeRemindersProvider =
    StreamProvider<List<Reminder>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchActiveReminders();
});

class RemindersNotifier extends StateNotifier<void> {
  final Ref _ref;

  RemindersNotifier(this._ref) : super(null);

  Future<void> addReminder({
    required String title,
    String description = '',
    required DateTime time,
    String repeatFrequency = 'none',
  }) async {
    final db = _ref.read(databaseProvider);
    final id = await db.insertReminder(RemindersCompanion.insert(
      title: title,
      description: drift.Value(description),
      reminderTime: time,
      repeatFrequency: drift.Value(repeatFrequency),
    ));

    // Schedule notification
    await NotificationService.instance.scheduleNotification(
      id: id,
      title: title,
      body: description.isNotEmpty ? description : 'Reminder: $title',
      scheduledTime: time,
    );
  }

  Future<void> markCompleted(Reminder reminder) async {
    final db = _ref.read(databaseProvider);
    await db.updateReminder(reminder.copyWith(
      isCompleted: true,
      updatedAt: DateTime.now(),
    ));

    // Cancel scheduled notification
    await NotificationService.instance.cancelNotification(reminder.id);

    // Handle repeat logic here if needed
  }

  Future<void> deleteReminder(int id) async {
    final db = _ref.read(databaseProvider);
    await db.deleteReminder(id);
    await NotificationService.instance.cancelNotification(id);
  }
}

final remindersProvider =
    StateNotifierProvider<RemindersNotifier, void>((ref) {
  return RemindersNotifier(ref);
});
