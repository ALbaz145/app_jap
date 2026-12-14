import '../models/chapter.dart';
import '../models/content_index.dart';
import '../models/lesson_search_result.dart';

/// Loads the guide content packaged in `assets/content/`.
///
/// Implementations are expected to cache parsed data in memory and to throw
/// `ContentException` on failure (never swallow errors).
abstract interface class ContentRepository {
  /// Reads and parses `assets/content/index.json`.
  Future<ContentIndex> loadIndex();

  /// Reads and parses `assets/content/chapters/<chapterId>.json`.
  ///
  /// Throws a `ContentException` with `chapterNotFound` when the id is absent
  /// from the index.
  Future<Chapter> loadChapter(String chapterId);

  /// All lessons of every chapter, flattened and ordered.
  Future<List<Lesson>> loadLessons();

  /// Markdown body of a single lesson, addressed by its lesson id.
  ///
  /// Throws a `ContentException` with `lessonNotFound` for unknown ids.
  Future<String> loadLessonContent(String lessonId);

  /// Case-insensitive text search across every lesson body.
  ///
  /// An empty or blank query returns an empty list.
  Future<List<LessonSearchResult>> search(String query);
}
