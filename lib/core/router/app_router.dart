import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/splash/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/habits/presentation/screens/habits_screen.dart';
import '../../features/habits/presentation/screens/create_habit_screen.dart';
import '../../features/habits/presentation/screens/habit_detail_screen.dart';
import '../../features/focus/presentation/screens/focus_timer_screen.dart';
import '../../features/notes/presentation/screens/notes_screen.dart';
import '../../features/notes/presentation/screens/note_editor_screen.dart';
import '../../features/reminders/presentation/screens/reminders_screen.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../widgets/bottom_nav_shell.dart';

/// Route names used throughout the app.
class AppRoutes {
  AppRoutes._();
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String habits = '/habits';
  static const String createHabit = '/habits/create';
  static const String editHabit = '/habits/edit/:id';
  static const String habitDetail = '/habits/:id';
  static const String focus = '/focus';
  static const String notes = '/notes';
  static const String noteEditor = '/notes/editor';
  static const String editNote = '/notes/editor/:id';
  static const String reminders = '/reminders';
  static const String analytics = '/analytics';
  static const String settings = '/settings';
}

/// The global navigator key.
final rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// go_router configuration provider.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      // ── Splash ────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // ── Onboarding ────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // ── Shell Route (Bottom Navigation) ───────────────────────────────
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => BottomNavShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.habits,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HabitsScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.focus,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FocusTimerScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.notes,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: NotesScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),

      // ── Full-screen Routes ────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.createHabit,
        builder: (context, state) => const CreateHabitScreen(),
      ),
      GoRoute(
        path: AppRoutes.editHabit,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return CreateHabitScreen(habitId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.habitDetail,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return HabitDetailScreen(habitId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.noteEditor,
        builder: (context, state) => const NoteEditorScreen(),
      ),
      GoRoute(
        path: AppRoutes.editNote,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return NoteEditorScreen(noteId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.reminders,
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: AppRoutes.analytics,
        builder: (context, state) => const AnalyticsScreen(),
      ),
    ],
  );
});
