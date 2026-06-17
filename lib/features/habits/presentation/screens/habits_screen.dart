import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/habits_provider.dart';
import '../widgets/habit_tile.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/router/app_router.dart';
import 'package:go_router/go_router.dart';

/// Main habits list screen showing today's habits with completion status.
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsListProvider);
    final todayEntries = ref.watch(todayEntriesProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            title: const Text('Habits'),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.filter_list_rounded),
                tooltip: 'Filter',
              ),
            ],
          ),

          // ── Content ─────────────────────────────────────────────────
          habitsAsync.when(
            data: (habits) {
              if (habits.isEmpty) {
                return SliverFillRemaining(
                  child: EmptyStateWidget(
                    icon: Icons.repeat_rounded,
                    title: 'No habits yet',
                    subtitle:
                        'Create your first habit and start building momentum!',
                    action: FilledButton.icon(
                      onPressed: () => context.push(AppRoutes.createHabit),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('Create Habit'),
                    ),
                  ),
                );
              }

              return todayEntries.when(
                data: (entries) {
                  // Build a set of completed habit IDs for today
                  final completedIds =
                      entries.map((e) => e.habitId).toSet();

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    sliver: SliverList.separated(
                      itemCount: habits.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final habit = habits[index];
                        final isCompleted = completedIds.contains(habit.id);
                        return HabitTile(
                          habit: habit,
                          isCompleted: isCompleted,
                          onToggle: () => ref
                              .read(habitsListProvider.notifier)
                              .toggleHabit(habit.id, DateTime.now()),
                          onTap: () =>
                              context.push('/habits/${habit.id}'),
                        );
                      },
                    ),
                  );
                },
                loading: () =>
                    const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
                error: (e, _) =>
                    SliverFillRemaining(child: Center(child: Text('Error: $e'))),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) =>
                SliverFillRemaining(child: Center(child: Text('Error: $e'))),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createHabit),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Habit'),
      ),
    );
  }
}
