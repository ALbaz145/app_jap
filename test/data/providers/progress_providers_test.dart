import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/progress.dart';
import 'package:app_jap/data/providers/progress_providers.dart';
import 'package:app_jap/data/repositories/progress_repository.dart';

class FakeProgressRepository implements ProgressRepository {
  FakeProgressRepository({this.progress = Progress.empty, this.saveError});

  Progress progress;
  Object? saveError;

  @override
  Future<Progress> loadProgress() async => progress;

  @override
  Future<void> saveProgress(Progress progress) async {
    final error = saveError;
    if (error != null) throw error;
    this.progress = progress;
  }
}

void main() {
  ProviderContainer buildContainer(FakeProgressRepository repository) {
    final container = ProviderContainer(
      overrides: [progressRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('loads initial progress and publishes persisted updates', () async {
    final repository = FakeProgressRepository(
      progress: Progress(completedLessonIds: ['lesson-a']),
    );
    final container = buildContainer(repository);

    expect(await container.read(progressProvider.future), repository.progress);

    final notifier = container.read(progressProvider.notifier);
    await notifier.markLessonCompleted('lesson-b');
    await notifier.setLastOpenedLesson('lesson-c');

    final updated = container.read(progressProvider).requireValue;
    expect(updated.completedLessonIds, {'lesson-a', 'lesson-b'});
    expect(updated.lastOpenedLessonId, 'lesson-c');
    expect(repository.progress.lastOpenedLessonId, 'lesson-c');
  });

  test('exposes loading failures as AsyncError', () async {
    final container = ProviderContainer(
      overrides: [
        progressRepositoryProvider.overrideWithValue(_FailingLoadRepository()),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(progressProvider.future),
      throwsA(isA<StateError>()),
    );
    expect(container.read(progressProvider).hasError, isTrue);
  });

  test('reports write failures and preserves the loaded snapshot', () async {
    final repository = FakeProgressRepository()..saveError = StateError('disk');
    final container = buildContainer(repository);
    await container.read(progressProvider.future);

    await expectLater(
      container.read(progressProvider.notifier).markLessonCompleted('lesson-a'),
      throwsA(isA<StateError>()),
    );
    expect(container.read(progressProvider).hasError, isTrue);
    expect(repository.progress.completedLessonIds, isEmpty);
  });
}

class _FailingLoadRepository implements ProgressRepository {
  @override
  Future<Progress> loadProgress() async => throw StateError('load failed');

  @override
  Future<void> saveProgress(Progress progress) async {}
}
