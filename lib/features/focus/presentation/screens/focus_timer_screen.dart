import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/focus_provider.dart';

/// Screen for the Pomodoro focus timer.
class FocusTimerScreen extends ConsumerWidget {
  const FocusTimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(focusTimerProvider);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Timer'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Timer Display
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 250,
                  height: 250,
                  child: CircularProgressIndicator(
                    value: timerState.progress,
                    strokeWidth: 12,
                    backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      timerState.isBreak
                          ? const Color(0xFF10B981)
                          : colorScheme.primary,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(timerState.remainingSeconds),
                      style: textTheme.displayLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timerState.isBreak ? 'Break Time' : 'Focus Time',
                      style: textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 48),

            // Cycle Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                timerState.totalCycles,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < timerState.currentCycle
                        ? colorScheme.primary
                        : colorScheme.primaryContainer.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Cycle ${timerState.currentCycle} of ${timerState.totalCycles}',
              style: textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 48),

            // Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!timerState.isRunning && timerState.remainingSeconds == timerState.totalSeconds)
                  FilledButton.icon(
                    onPressed: () => ref.read(focusTimerProvider.notifier).start(),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Focus'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  )
                else ...[
                  IconButton.filledTonal(
                    onPressed: () => ref.read(focusTimerProvider.notifier).stop(),
                    icon: const Icon(Icons.stop_rounded),
                    iconSize: 32,
                    padding: const EdgeInsets.all(16),
                  ),
                  const SizedBox(width: 24),
                  IconButton.filled(
                    onPressed: () {
                      if (timerState.isRunning) {
                        ref.read(focusTimerProvider.notifier).pause();
                      } else {
                        ref.read(focusTimerProvider.notifier).resume();
                      }
                    },
                    icon: Icon(timerState.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    iconSize: 48,
                    padding: const EdgeInsets.all(24),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
