import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chapter.dart';
import '../models/content_index.dart';
import '../models/lesson_search_result.dart';
import '../repositories/asset_content_repository.dart';
import '../repositories/content_repository.dart';

/// Content is read from bundled assets, so failures are deterministic (a
/// missing or corrupt file never fixes itself). Returning `null` disables
/// Riverpod's automatic retry-with-backoff and surfaces errors immediately.
Duration? _noRetryContent(int retryCount, Object error) => null;

/// Content source used by the whole app. Override in tests to inject a fake.
final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => AssetContentRepository(),
);

/// Global guide metadata (`assets/content/index.json`).
final contentIndexProvider = FutureProvider<ContentIndex>(
  (ref) => ref.watch(contentRepositoryProvider).loadIndex(),
  retry: _noRetryContent,
);

/// Single chapter, addressed by its id (e.g. `basic-grammar`).
final chapterProvider = FutureProvider.family<Chapter, String>(
  (ref, chapterId) =>
      ref.watch(contentRepositoryProvider).loadChapter(chapterId),
  retry: _noRetryContent,
);

/// Every lesson of every chapter, flattened and ordered.
final lessonsProvider = FutureProvider<List<Lesson>>(
  (ref) => ref.watch(contentRepositoryProvider).loadLessons(),
  retry: _noRetryContent,
);

/// Markdown body of one lesson, addressed by its lesson id.
final lessonContentProvider = FutureProvider.family<String, String>(
  (ref, lessonId) =>
      ref.watch(contentRepositoryProvider).loadLessonContent(lessonId),
  retry: _noRetryContent,
);

/// Case-insensitive search across all lesson bodies (blank query = no hits).
final lessonSearchProvider =
    FutureProvider.family<List<LessonSearchResult>, String>(
      (ref, query) => ref.watch(contentRepositoryProvider).search(query),
      retry: _noRetryContent,
    );
