import 'package:flutter/material.dart';

class HabitProgressChart extends StatelessWidget {
  final int habitId;
  final Color color;

  const HabitProgressChart({
    super.key,
    required this.habitId,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Placeholder for fl_chart implementation
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          'Progress Chart (Placeholder)',
          style: TextStyle(color: color),
        ),
      ),
    );
  }
}
