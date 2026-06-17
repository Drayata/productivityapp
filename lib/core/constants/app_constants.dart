/// Application-wide constants for the Momentum productivity app.
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Momentum';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Build productive routines through habit tracking, focus sessions, reminders, notes, and time management.';

  // Onboarding
  static const String onboardingCompletedKey = 'onboarding_completed';

  // Default Pomodoro Settings
  static const int defaultFocusDuration = 25; // minutes
  static const int defaultShortBreak = 5; // minutes
  static const int defaultLongBreak = 15; // minutes
  static const int defaultCycles = 4;

  // Default Snooze Options (minutes)
  static const List<int> snoozeOptions = [5, 10, 15, 30];

  // Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(seconds: 2);

  // Habit Frequencies
  static const String frequencyDaily = 'daily';
  static const String frequencyWeekly = 'weekly';
  static const String frequencyMonthly = 'monthly';
  static const String frequencyCustom = 'custom';

  // Habit Target Types
  static const String targetOnce = 'once';
  static const String targetMultiple = 'multiple';
  static const String targetNumeric = 'numeric';

  // Focus Session Status
  static const String sessionCompleted = 'completed';
  static const String sessionCancelled = 'cancelled';
  static const String sessionInProgress = 'in_progress';

  // Reminder Repeat Frequencies
  static const String repeatNone = 'none';
  static const String repeatDaily = 'daily';
  static const String repeatWeekly = 'weekly';
  static const String repeatMonthly = 'monthly';

  // Notification Channel IDs
  static const String habitChannelId = 'momentum_habits';
  static const String focusChannelId = 'momentum_focus';
  static const String reminderChannelId = 'momentum_reminders';

  // Database
  static const String databaseName = 'momentum.db';
  static const int databaseVersion = 1;
}
