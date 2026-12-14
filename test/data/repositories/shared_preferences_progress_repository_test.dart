import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_jap/data/models/progress.dart';
import 'package:app_jap/data/models/progress_exception.dart';
import 'package:app_jap/data/repositories/shared_preferences_progress_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferencesProgressRepository> buildRepository() async {
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesProgressRepository(preferences: preferences);
  }

  test('returns an empty snapshot when progress is absent', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = await buildRepository();

    expect(await repository.loadProgress(), Progress.empty);
  });

  test('persists and restores completed and last-opened lesson IDs', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = await buildRepository();
    final expected = Progress(
      completedLessonIds: ['lesson-a', 'lesson-c'],
      lastOpenedLessonId: 'lesson-b',
    );

    await repository.saveProgress(expected);

    final restored = await repository.loadProgress();
    expect(restored.completedLessonIds, expected.completedLessonIds);
    expect(restored.lastOpenedLessonId, 'lesson-b');
  });

  test(
    'reports corrupt persisted data instead of silently resetting it',
    () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesProgressRepository.storageKey: '{not json',
      });
      final repository = await buildRepository();

      await expectLater(
        repository.loadProgress(),
        throwsA(isA<ProgressException>()),
      );
    },
  );
}
