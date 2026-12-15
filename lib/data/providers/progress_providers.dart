import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/progress.dart';
import '../repositories/progress_repository.dart';
import '../repositories/shared_preferences_progress_repository.dart';

/// Progress storage used by the app. Override in tests to inject a fake.
final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => SharedPreferencesProgressRepository(),
);

/// Loads and exposes the current progress, with mutations persisted before
/// the new snapshot is published.
final progressProvider = AsyncNotifierProvider<ProgressNotifier, Progress>(
  ProgressNotifier.new,
);

class ProgressNotifier extends AsyncNotifier<Progress> {
  Progress? _currentProgress;

  @override
  Future<Progress> build() async {
    final progress = await ref.watch(progressRepositoryProvider).loadProgress();
    _currentProgress = progress;
    return progress;
  }

  /// Marks [lessonId] as complete and saves the updated snapshot.
  Future<void> markLessonCompleted(String lessonId) async {
    _validateLessonId(lessonId);
    await _saveUpdate((current) => current.markLessonCompleted(lessonId));
  }

  /// Marks [lessonId] as incomplete and saves the updated snapshot.
  Future<void> markLessonIncomplete(String lessonId) async {
    _validateLessonId(lessonId);
    await _saveUpdate((current) => current.markLessonIncomplete(lessonId));
  }

  /// Records the most recently opened [lessonId] and saves it.
  Future<void> setLastOpenedLesson(String lessonId) async {
    _validateLessonId(lessonId);
    await _saveUpdate((current) => current.withLastOpenedLesson(lessonId));
  }

  Future<void> _saveUpdate(Progress Function(Progress) update) async {
    final current = _currentProgress ?? await future;
    final updated = update(current);
    try {
      await ref.read(progressRepositoryProvider).saveProgress(updated);
      _currentProgress = updated;
      state = AsyncData(updated);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  void _validateLessonId(String lessonId) {
    if (lessonId.trim().isEmpty) {
      throw ArgumentError.value(
        lessonId,
        'lessonId',
        'Lesson ID must not be blank.',
      );
    }
  }
}
