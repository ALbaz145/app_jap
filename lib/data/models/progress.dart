/// Immutable snapshot of the user's reading progress.
final class Progress {
  factory Progress({
    Iterable<String> completedLessonIds = const [],
    String? lastOpenedLessonId,
  }) {
    final completedIds = Set<String>.unmodifiable(completedLessonIds);
    if (completedIds.any((id) => id.trim().isEmpty)) {
      throw ArgumentError.value(
        completedLessonIds,
        'completedLessonIds',
        'Lesson IDs must not be blank.',
      );
    }
    if (lastOpenedLessonId != null && lastOpenedLessonId.trim().isEmpty) {
      throw ArgumentError.value(
        lastOpenedLessonId,
        'lastOpenedLessonId',
        'Lesson ID must not be blank.',
      );
    }

    return Progress._(completedIds, lastOpenedLessonId);
  }

  const Progress._(this.completedLessonIds, this.lastOpenedLessonId);

  static const empty = Progress._({}, null);

  final Set<String> completedLessonIds;
  final String? lastOpenedLessonId;

  bool isLessonCompleted(String lessonId) =>
      completedLessonIds.contains(lessonId);

  Progress markLessonCompleted(String lessonId) {
    if (lessonId.trim().isEmpty) {
      throw ArgumentError.value(
        lessonId,
        'lessonId',
        'Lesson ID must not be blank.',
      );
    }
    return Progress(
      completedLessonIds: {...completedLessonIds, lessonId},
      lastOpenedLessonId: lastOpenedLessonId,
    );
  }

  Progress markLessonIncomplete(String lessonId) {
    if (lessonId.trim().isEmpty) {
      throw ArgumentError.value(
        lessonId,
        'lessonId',
        'Lesson ID must not be blank.',
      );
    }
    return Progress(
      completedLessonIds: completedLessonIds.where((id) => id != lessonId),
      lastOpenedLessonId: lastOpenedLessonId,
    );
  }

  Progress withLastOpenedLesson(String lessonId) {
    if (lessonId.trim().isEmpty) {
      throw ArgumentError.value(
        lessonId,
        'lessonId',
        'Lesson ID must not be blank.',
      );
    }
    return Progress(
      completedLessonIds: completedLessonIds,
      lastOpenedLessonId: lessonId,
    );
  }

  Map<String, Object?> toJson() => {
    'completedLessonIds': completedLessonIds.toList()..sort(),
    'lastOpenedLessonId': lastOpenedLessonId,
  };

  factory Progress.fromJson(Map<String, Object?> json) {
    final completedLessonIds = json['completedLessonIds'];
    final lastOpenedLessonId = json['lastOpenedLessonId'];
    if (completedLessonIds is! List<Object?> ||
        completedLessonIds.any((id) => id is! String) ||
        (lastOpenedLessonId != null && lastOpenedLessonId is! String)) {
      throw const FormatException('Progress data has an invalid shape.');
    }

    return Progress(
      completedLessonIds: completedLessonIds.cast<String>(),
      lastOpenedLessonId: lastOpenedLessonId as String?,
    );
  }
}
