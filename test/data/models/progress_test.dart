import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/progress.dart';

void main() {
  test('progress snapshots are immutable and encode deterministically', () {
    final sourceIds = {'lesson-b', 'lesson-a'};
    final progress = Progress(
      completedLessonIds: sourceIds,
      lastOpenedLessonId: 'lesson-b',
    );
    sourceIds.add('lesson-c');

    expect(progress.completedLessonIds, {'lesson-a', 'lesson-b'});
    expect(progress.toJson(), {
      'completedLessonIds': ['lesson-a', 'lesson-b'],
      'lastOpenedLessonId': 'lesson-b',
    });
    expect(
      Progress.fromJson(progress.toJson()).completedLessonIds,
      progress.completedLessonIds,
    );
  });

  test('progress parser rejects malformed fields', () {
    expect(
      () => Progress.fromJson({'completedLessonIds': 'lesson-a'}),
      throwsFormatException,
    );
  });

  test('marking a lesson incomplete removes only its completed ID', () {
    final progress = Progress(
      completedLessonIds: ['lesson-a', 'lesson-b'],
      lastOpenedLessonId: 'lesson-b',
    );

    final updated = progress.markLessonIncomplete('lesson-a');

    expect(updated.completedLessonIds, {'lesson-b'});
    expect(updated.lastOpenedLessonId, 'lesson-b');
    expect(progress.completedLessonIds, {'lesson-a', 'lesson-b'});
  });

  test('marking complete and opening lessons preserve other fields', () {
    final progress = Progress.empty
        .markLessonCompleted('lesson-a')
        .withLastOpenedLesson('lesson-b');

    expect(progress.isLessonCompleted('lesson-a'), isTrue);
    expect(progress.lastOpenedLessonId, 'lesson-b');
  });
}
