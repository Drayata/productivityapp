import 'package:intl/intl.dart';

/// Extension methods on [DateTime] for convenience.
extension DateTimeExtensions on DateTime {
  /// Returns only the date portion (year, month, day) with time set to midnight.
  DateTime get dateOnly => DateTime(year, month, day);

  /// Whether this date is today.
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Whether this date is yesterday.
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Whether this date is tomorrow.
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Whether this date is in the same week as [other].
  bool isSameWeek(DateTime other) {
    final startOfWeek = subtract(Duration(days: weekday - 1)).dateOnly;
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    final otherDate = other.dateOnly;
    return !otherDate.isBefore(startOfWeek) && !otherDate.isAfter(endOfWeek);
  }

  /// Whether this date is in the same month as [other].
  bool isSameMonth(DateTime other) {
    return year == other.year && month == other.month;
  }

  /// Whether this date is in the same day as [other].
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Formatted string like "Mon, Jun 17"
  String get shortFormatted => DateFormat('EEE, MMM d').format(this);

  /// Formatted string like "June 17, 2026"
  String get longFormatted => DateFormat('MMMM d, yyyy').format(this);

  /// Formatted string like "Jun 17"
  String get monthDay => DateFormat('MMM d').format(this);

  /// Formatted time like "2:30 PM"
  String get timeFormatted => DateFormat('h:mm a').format(this);

  /// Relative time string (e.g., "Today", "Yesterday", "Jun 15")
  String get relativeDate {
    if (isToday) return 'Today';
    if (isYesterday) return 'Yesterday';
    if (isTomorrow) return 'Tomorrow';
    if (DateTime.now().difference(this).inDays < 7) {
      return DateFormat('EEEE').format(this);
    }
    return monthDay;
  }

  /// Returns list of dates in the same month.
  List<DateTime> get daysInMonth {
    final first = DateTime(year, month, 1);
    final last = DateTime(year, month + 1, 0);
    return List.generate(
      last.day,
      (i) => first.add(Duration(days: i)),
    );
  }

  /// Returns start of the week (Monday).
  DateTime get startOfWeek => subtract(Duration(days: weekday - 1)).dateOnly;

  /// Returns end of the week (Sunday).
  DateTime get endOfWeek =>
      add(Duration(days: DateTime.daysPerWeek - weekday)).dateOnly;
}
