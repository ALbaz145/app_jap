import 'package:app_jap/data/models/chapter.dart';
import 'package:app_jap/data/models/content_exception.dart';
import 'package:app_jap/data/models/content_index.dart';
import 'package:app_jap/data/models/lesson_search_result.dart';
import 'package:app_jap/data/repositories/content_repository.dart';

/// Repository double that always fails with a typed [ContentException].
class FailingContentRepository implements ContentRepository {
  const FailingContentRepository([this.kind = ContentErrorKind.assetNotFound]);

  final ContentErrorKind kind;

  Never _fail([String message = 'content unavailable']) {
    throw ContentException(kind, message, path: 'assets/content/index.json');
  }

  @override
  Future<ContentIndex> loadIndex() async => _fail();

  @override
  Future<Chapter> loadChapter(String chapterId) async =>
      _fail('chapter $chapterId');

  @override
  Future<List<Lesson>> loadLessons() async => _fail();

  @override
  Future<String> loadLessonContent(String lessonId) async =>
      _fail('lesson $lessonId');

  @override
  Future<List<LessonSearchResult>> search(String query) async => _fail();
}
