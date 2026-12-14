import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/content_exception.dart';
import 'package:app_jap/data/models/lesson_search_result.dart';
import 'package:app_jap/data/repositories/asset_content_repository.dart';

import '../fakes/content_fixtures.dart';
import '../fakes/fake_asset_bundle.dart';

void main() {
  late FakeAssetBundle bundle;
  late AssetContentRepository repository;

  setUp(() {
    bundle = FakeAssetBundle(fixtureAssets());
    repository = AssetContentRepository(bundle: bundle);
  });

  ContentException asContentException(Object? error) {
    expect(error, isA<ContentException>());
    return error as ContentException;
  }

  group('loadIndex', () {
    test('parses the index from assets', () async {
      final index = await repository.loadIndex();

      expect(index.title, 'Fixture Guide');
      expect(index.chapters.single.id, 'fixture-chapter');
      expect(bundle.reads, ['assets/content/index.json']);
    });

    test('caches the parsed index', () async {
      final first = await repository.loadIndex();
      final second = await repository.loadIndex();

      expect(identical(first, second), isTrue);
      expect(bundle.reads, hasLength(1));
    });

    test('reports a missing index as assetNotFound', () async {
      final empty = AssetContentRepository(bundle: FakeAssetBundle(const {}));

      final error = await empty.loadIndex().then<Object?>(
        (_) => null,
        onError: (e) => e,
      );

      expect(asContentException(error).kind, ContentErrorKind.assetNotFound);
      expect(asContentException(error).path, 'assets/content/index.json');
    });

    test('reports malformed JSON as invalidJson', () async {
      final broken = AssetContentRepository(
        bundle: FakeAssetBundle({'assets/content/index.json': '{ not json'}),
      );

      final error = await broken.loadIndex().then<Object?>(
        (_) => null,
        onError: (e) => e,
      );

      expect(asContentException(error).kind, ContentErrorKind.invalidJson);
      expect(asContentException(error).path, 'assets/content/index.json');
    });

    test('reports a JSON array as invalidJson', () async {
      final list = AssetContentRepository(
        bundle: FakeAssetBundle({'assets/content/index.json': '[1, 2, 3]'}),
      );

      final error = await list.loadIndex().then<Object?>(
        (_) => null,
        onError: (e) => e,
      );

      expect(asContentException(error).kind, ContentErrorKind.invalidJson);
    });

    test('reports a schema violation as invalidSchema', () async {
      final invalid = AssetContentRepository(
        bundle: FakeAssetBundle({
          'assets/content/index.json': '{"schemaVersion": 1, "title": "x"}',
        }),
      );

      final error = await invalid.loadIndex().then<Object?>(
        (_) => null,
        onError: (e) => e,
      );

      expect(asContentException(error).kind, ContentErrorKind.invalidSchema);
    });
  });

  group('loadChapter', () {
    test('parses and caches the chapter', () async {
      final chapter = await repository.loadChapter('fixture-chapter');

      expect(chapter.lessons.map((l) => l.id), ['first', 'second', 'first_ex']);
      final again = await repository.loadChapter('fixture-chapter');
      expect(identical(chapter, again), isTrue);
      expect(bundle.reads.where((path) => path.endsWith('.json')), [
        'assets/content/index.json',
        'assets/content/chapters/fixture-chapter.json',
      ]);
    });

    test('fails for an unknown chapter id', () async {
      final error = await repository
          .loadChapter('nope')
          .then<Object?>((_) => null, onError: (e) => e);

      expect(asContentException(error).kind, ContentErrorKind.chapterNotFound);
      expect(asContentException(error).message, contains('nope'));
    });

    test('fails when the chapter file declares a different id', () async {
      final assets = fixtureAssets()
        ..['assets/content/chapters/fixture-chapter.json'] = fixtureChapterJson
            .replaceAll('fixture-chapter', 'other-id');
      final mismatched = AssetContentRepository(
        bundle: FakeAssetBundle(assets),
      );

      final error = await mismatched
          .loadChapter('fixture-chapter')
          .then<Object?>((_) => null, onError: (e) => e);

      expect(asContentException(error).kind, ContentErrorKind.invalidSchema);
    });

    test('fails when the chapter file is missing', () async {
      final assets = fixtureAssets()
        ..remove('assets/content/chapters/fixture-chapter.json');
      final incomplete = AssetContentRepository(
        bundle: FakeAssetBundle(assets),
      );

      final error = await incomplete
          .loadChapter('fixture-chapter')
          .then<Object?>((_) => null, onError: (e) => e);

      expect(asContentException(error).kind, ContentErrorKind.assetNotFound);
    });
  });

  group('loadLessons', () {
    test('flattens every chapter in order', () async {
      final lessons = await repository.loadLessons();

      expect(lessons.map((l) => l.id), ['first', 'second', 'first_ex']);
      expect(lessons.first.order, 1);
      expect(lessons.last.isPractice, isTrue);
      expect(() => lessons.add(lessons.first), throwsUnsupportedError);
    });
  });

  group('loadLessonContent', () {
    test('reads the markdown body of a lesson', () async {
      final body = await repository.loadLessonContent('first');

      expect(body, contains('The particles'));
      expect(body, startsWith('# First Lesson'));
    });

    test('caches lesson bodies', () async {
      await repository.loadLessonContent('first');
      await repository.loadLessonContent('first');

      expect(
        bundle.reads.where((path) => path.endsWith('first.md')),
        hasLength(1),
      );
    });

    test('fails for an unknown lesson id', () async {
      final error = await repository
          .loadLessonContent('missing')
          .then<Object?>((_) => null, onError: (e) => e);

      expect(asContentException(error).kind, ContentErrorKind.lessonNotFound);
      expect(asContentException(error).message, contains('missing'));
    });

    test('fails for an empty lesson body', () async {
      final assets = fixtureAssets()
        ..['assets/content/lessons/first.md'] = '   \n';
      final repositoryWithEmpty = AssetContentRepository(
        bundle: FakeAssetBundle(assets),
      );

      final error = await repositoryWithEmpty
          .loadLessonContent('first')
          .then<Object?>((_) => null, onError: (e) => e);

      expect(asContentException(error).kind, ContentErrorKind.invalidSchema);
      expect(asContentException(error).path, 'assets/content/lessons/first.md');
    });
  });

  group('search', () {
    test('finds lessons ignoring case and returns a snippet', () async {
      final results = await repository.search('PARTICLES');

      expect(results, hasLength(1));
      expect(results.single.lesson.id, 'first');
      expect(results.single.snippet, contains('particles'));
      expect(results.single, isA<LessonSearchResult>());
      expect(results.single.hashCode, results.single.hashCode);
      expect(results.single, results.single);
    });

    test('collapses whitespace inside the snippet', () async {
      final results = await repository.search('Bob is a student');

      expect(results.single.snippet, isNot(contains('\n')));
    });

    test('returns an empty list for a blank query', () async {
      expect(await repository.search('   '), isEmpty);
      expect(bundle.reads, isEmpty);
    });

    test('returns an empty list when nothing matches', () async {
      expect(await repository.search('katakana'), isEmpty);
    });
  });
}
