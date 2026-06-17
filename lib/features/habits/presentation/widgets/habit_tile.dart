import 'package:flutter/material.dart';
import '../../../../core/database/app_database.dart';

/// A habit tile widget showing habit info and completion checkbox.
class HabitTile extends StatelessWidget {
  final Habit habit;
  final bool isCompleted;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const HabitTile({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.onToggle,
    required this.onTap,
  });

  IconData _getIconData(String iconName) {
    // Map common icon names to Material icons
    final iconMap = <String, IconData>{
      'check_circle': Icons.check_circle_rounded,
      'fitness_center': Icons.fitness_center_rounded,
      'favorite': Icons.favorite_rounded,
      'school': Icons.school_rounded,
      'self_improvement': Icons.self_improvement_rounded,
      'local_drink': Icons.local_drink_rounded,
      'menu_book': Icons.menu_book_rounded,
      'bedtime': Icons.bedtime_rounded,
      'directions_run': Icons.directions_run_rounded,
      'music_note': Icons.music_note_rounded,
      'code': Icons.code_rounded,
      'brush': Icons.brush_rounded,
      'restaurant': Icons.restaurant_rounded,
      'medication': Icons.medication_rounded,
    };
    return iconMap[iconName] ?? Icons.check_circle_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final habitColor = Color(habit.color);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              // Completion checkbox
              GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? habitColor
                        : habitColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: !isCompleted
                        ? Border.all(
                            color: habitColor.withValues(alpha: 0.3),
                            width: 2,
                          )
                        : null,
                  ),
                  child: isCompleted
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 22,
                        )
                      : Icon(
                          _getIconData(habit.icon),
                          color: habitColor,
                          size: 20,
                        ),
                ),
              ),
              const SizedBox(width: 14),
              // Habit info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: isCompleted
                            ? colorScheme.onSurface.withValues(alpha: 0.4)
                            : null,
                      ),
                    ),
                    if (habit.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        habit.description,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.4),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // Arrow
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurface.withValues(alpha: 0.3),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
