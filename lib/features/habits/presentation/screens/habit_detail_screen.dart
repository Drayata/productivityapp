import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../main.dart';
import '../providers/habits_provider.dart';
import '../widgets/habit_calendar.dart';
import '../widgets/habit_progress_chart.dart';

/// Detailed view of a single habit with calendar, stats, and progress chart.
class HabitDetailScreen extends ConsumerWidget {
  final int habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitAsync = ref.watch(habitDetailProvider(habitId));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return habitAsync.when(
      data: (habit) {
        final habitColor = Color(habit.color);
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // ── AppBar ──────────────────────────────────────────
              SliverAppBar.large(
                title: Text(habit.name),
                leading: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                actions: [
                  IconButton(
                    onPressed: () => context.push('/habits/edit/${habit.id}'),
                    icon: const Icon(Icons.edit_rounded),
                  ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'archive',
                        child: Text('Archive'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: colorScheme.error),
                        ),
                      ),
                    ],
                    onSelected: (value) async {
                      if (value == 'delete') {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete Habit'),
                            content: const Text(
                                'This will permanently delete this habit and all its history. This action cannot be undone.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: colorScheme.error,
                                ),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          final db = ref.read(databaseProvider);
                          await db.deleteHabit(habit.id);
                          ref.invalidate(habitsListProvider);
                          if (context.mounted) context.pop();
                        }
                      }
                    },
                  ),
                ],
              ),

              // ── Stats Row ────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _StatsRow(habitId: habitId, habitColor: habitColor),
                ),
              ),

              // ── Calendar ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'This Month',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          HabitCalendar(
                            habitId: habitId,
                            color: habitColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── Progress Chart ───────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Weekly Progress',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: HabitProgressChart(
                              habitId: habitId,
                              color: habitColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── Info Section ─────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Details',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _DetailRow(
                            label: 'Frequency',
                            value: habit.frequency.capitalize(),
                          ),
                          _DetailRow(
                            label: 'Goal',
                            value: _formatTarget(habit),
                          ),
                          _DetailRow(
                            label: 'Started',
                            value: habit.startDate.longFormatted,
                          ),
                          if (habit.description.isNotEmpty)
                            _DetailRow(
                              label: 'Description',
                              value: habit.description,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
    );
  }

  String _formatTarget(Habit habit) {
    switch (habit.targetType) {
      case 'once':
        return 'Complete once';
      case 'multiple':
        return '${habit.targetValue} times';
      case 'numeric':
        return 'Goal: ${habit.targetValue}';
      default:
        return 'Complete';
    }
  }
}

class _StatsRow extends ConsumerWidget {
  final int habitId;
  final Color habitColor;

  const _StatsRow({required this.habitId, required this.habitColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(habitStatsProvider(habitId));
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return statsAsync.when(
      data: (stats) {
        return Row(
          children: [
            _StatCard(
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFF97316),
              value: '${stats.currentStreak}',
              label: 'Streak',
            ),
            const SizedBox(width: 8),
            _StatCard(
              icon: Icons.check_circle_rounded,
              iconColor: const Color(0xFF10B981),
              value: '${stats.totalCompletions}',
              label: 'Total',
            ),
            const SizedBox(width: 8),
            _StatCard(
              icon: Icons.trending_up_rounded,
              iconColor: habitColor,
              value: '${stats.successRate}%',
              label: 'Rate',
            ),
          ].map((w) => Expanded(child: w)).toList(),
        );
      },
      loading: () => const SizedBox(
          height: 80, child: Center(child: CircularProgressIndicator())),
      error: (e, _) => const SizedBox.shrink(),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

extension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
