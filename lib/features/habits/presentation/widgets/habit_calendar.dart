import 'package:flutter/material.dart';

class HabitCalendar extends StatelessWidget {
  final int habitId;
  final Color color;

  const HabitCalendar({
    super.key,
    required this.habitId,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Placeholder for now as it requires complex grid building
    // Will be fully implemented if necessary, using riverpod to fetch the completion map
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          'Calendar View (Placeholder)',
          style: TextStyle(color: color),
        ),
      ),
    );
  }
}
