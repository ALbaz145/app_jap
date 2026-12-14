import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/lessons/presentation/lessons_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../../features/reader/presentation/lesson_reader_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../ui/app_shell.dart';

/// Typed route locations. Use these constants instead of raw strings so
/// navigation targets stay refactoring-safe.
abstract final class AppRoutes {
  static const String lessons = '/';
  static const String progress = '/progress';
  static const String settings = '/settings';
  static String lesson(String lessonId) => '/lesson/$lessonId';
}

/// Application router, exposed as a Riverpod provider so the widget tree can
/// watch it and tests can override it if needed.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.lessons,
    routes: [
      GoRoute(
        path: '/lesson/:lessonId',
        builder: (context, state) =>
            LessonReaderScreen(lessonId: state.pathParameters['lessonId']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.lessons,
                builder: (context, state) => const LessonsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
