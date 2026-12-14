/// Search result of a text query over the packaged lessons.
library;

import 'chapter.dart';

/// A lesson that contains the searched text plus a short excerpt.
class LessonSearchResult {
  const LessonSearchResult({required this.lesson, required this.snippet});

  final Lesson lesson;

  /// Text around the first occurrence of the query (whitespace collapsed).
  final String snippet;

  @override
  bool operator ==(Object other) =>
      other is LessonSearchResult &&
      other.lesson == lesson &&
      other.snippet == snippet;

  @override
  int get hashCode => Object.hash(lesson, snippet);
}
