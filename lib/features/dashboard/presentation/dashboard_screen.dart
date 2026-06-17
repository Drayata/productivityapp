import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../habits/presentation/providers/habits_provider.dart';
import '../../habits/presentation/widgets/habit_tile.dart';

/// The main dashboard providing an overview of the user's day.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsListProvider);
    final todayEntries = ref.watch(todayEntriesProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateTime.now().shortFormatted,
                      style: textTheme.titleMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ready to focus?',
                      style: textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Today's Habits ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Today's Habits",
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.habits),
                      child: const Text('See All'),
                    ),
                  ],
                ),
              ),
            ),

            // Habits List
            habitsAsync.when(
              data: (habits) {
                if (habits.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: Center(
                        child: Text('No habits created yet. Start building momentum!'),
                      ),
                    ),
                  );
                }

                return todayEntries.when(
                  data: (entries) {
                    final completedIds = entries.map((e) => e.habitId).toSet();
                    
                    // Show up to 3 habits on dashboard
                    final displayHabits = habits.take(3).toList();

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final habit = displayHabits[index];
                          final isCompleted = completedIds.contains(habit.id);
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: HabitTile(
                              habit: habit,
                              isCompleted: isCompleted,
                              onToggle: () => ref
                                  .read(habitsListProvider.notifier)
                                  .toggleHabit(habit.id, DateTime.now()),
                              onTap: () => context.push('/habits/${habit.id}'),
                            ),
                          );
                        },
                        childCount: displayHabits.length,
                      ),
                    );
                  },
                  loading: () => const SliverToBoxAdapter(
                      child: Center(child: CircularProgressIndicator())),
                  error: (e, _) => SliverToBoxAdapter(
                      child: Center(child: Text('Error loading entries'))),
                );
              },
              loading: () => const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverToBoxAdapter(
                  child: Center(child: Text('Error loading habits'))),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ── Quick Actions Grid ──────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        title: 'Focus Time',
                        subtitle: 'Start session',
                        icon: Icons.timer_rounded,
                        color: const Color(0xFF6366F1),
                        onTap: () => context.go(AppRoutes.focus),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _ActionCard(
                        title: 'New Note',
                        subtitle: 'Capture idea',
                        icon: Icons.note_add_rounded,
                        color: const Color(0xFFF59E0B),
                        onTap: () => context.push(AppRoutes.noteEditor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
