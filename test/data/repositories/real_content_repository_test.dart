import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/content_exception.dart';
import 'package:app_jap/data/repositories/asset_content_repository.dart';

/// Exercises the repository against the content actually bundled in
/// `assets/content/`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AssetContentRepository repository;

  setUp(() {
    repository = AssetContentRepository();
  });

  group('packaged index', () {
    test('loads the real guide metadata', () async {
      final index = await repository.loadIndex();

      expect(index.schemaVersion, 1);
      expect(index.title, contains('Tae Kim'));
      expect(index.author, 'Tae Kim');
      expect(index.license.name, contains('CC BY-NC-SA'));
      expect(
        index.license.url,
        'https://creativecommons.org/share-your-work/cclicenses/',
      );
      expect(index.source, 'https://guidetojapanese.org/learn/grammar');
      expect(index.notice, contains('adapted'));
      expect(index.chapters, hasLength(2));
      expect(index.chapters.first.id, 'basic-grammar');
      expect(index.chapters.first.title, 'Basic Grammar');
      expect(index.chapters.last.id, 'essential-grammar');
      expect(index.chapters.last.title, 'Essential Grammar');
      expect(index.chapters.map((chapter) => chapter.order), [1, 2]);
    });
  });

  group('packaged chapter', () {
    test('loads the Basic Grammar lessons in order', () async {
      final chapter = await repository.loadChapter('basic-grammar');

      expect(chapter.id, 'basic-grammar');
      expect(chapter.title, 'Basic Grammar');
      expect(chapter.source, contains('guidetojapanese.org'));
      expect(chapter.lessons, hasLength(18));
      expect(chapter.lessons.first.id, 'basic');
      expect(chapter.lessons.first.title, 'Chapter Overview');
      expect(chapter.lessons.last.id, 'adverbs');
      expect(
        chapter.lessons.map((lesson) => lesson.order),
        List<int>.generate(chapter.lessons.length, (i) => i + 1),
      );
    });

    test('marks the *_ex lessons as practice', () async {
      final chapter = await repository.loadChapter('basic-grammar');
      final practice = chapter.lessons
          .where((lesson) => lesson.isPractice)
          .toList();

      expect(practice, hasLength(6));
      expect(practice.map((lesson) => lesson.id), contains('stateofbeing_ex'));
      expect(practice.every((lesson) => lesson.id.endsWith('_ex')), isTrue);
    });

    test('every lesson points at an existing markdown file', () async {
      final lessons = await repository.loadLessons();

      expect(lessons, hasLength(37));
      for (final lesson in lessons) {
        final body = await repository.loadLessonContent(lesson.id);
        expect(body.trim(), isNotEmpty, reason: lesson.file);
      }
    });
  });

  group('packaged Essential Grammar chapter', () {
    test('loads all 19 lessons in verified series order', () async {
      final chapter = await repository.loadChapter('essential-grammar');

      expect(chapter.id, 'essential-grammar');
      expect(chapter.title, 'Essential Grammar');
      expect(chapter.order, 2);
      expect(
        chapter.source,
        'https://guidetojapanese.org/learn/category/grammar-guide/essential-grammar/',
      );
      expect(chapter.lessons, hasLength(19));
      expect(chapter.lessons.first.id, 'essential');
      expect(chapter.lessons.last.id, 'sentence_ending');
      expect(
        chapter.lessons.map((lesson) => lesson.order),
        List<int>.generate(chapter.lessons.length, (i) => i + 1),
      );
      expect(chapter.lessons.map((lesson) => lesson.id), [
        'essential',
        'polite',
        'people',
        'question',
        'compound',
        'teform',
        'potential',
        'surunaru',
        'conditionals',
        'must',
        'desire',
        'actionclause',
        'define',
        'try',
        'favors',
        'requests',
        'numbers',
        'slang',
        'sentence_ending',
      ]);
    });

    test(
      'stores lesson source links and attribution in each Markdown file',
      () async {
        final chapter = await repository.loadChapter('essential-grammar');

        for (final lesson in chapter.lessons) {
          expect(
            lesson.source,
            'https://guidetojapanese.org/learn/grammar/${lesson.id}',
          );
          expect(lesson.file, 'lessons/${lesson.id}.md');
          final body = await repository.loadLessonContent(lesson.id);
          expect(
            body,
            contains('https://guidetojapanese.org/learn/grammar/${lesson.id}'),
          );
          expect(body, contains('CC BY-NC-SA'));
        }
      },
    );
  });

  group('packaged lessons', () {
    test('loads the state-of-being lesson body', () async {
      final body = await repository.loadLessonContent('stateofbeing');

      expect(body, contains('state-of-being'));
      expect(body, contains('「だ」'));
      expect(body, contains('CC BY-NC-SA'), reason: 'attribution footer');
    });

    test('keeps attribution and source links in the JSON metadata', () async {
      final chapter = await repository.loadChapter('basic-grammar');

      for (final lesson in chapter.lessons) {
        expect(
          lesson.source,
          startsWith('https://guidetojapanese.org/learn/grammar/'),
        );
        expect(lesson.file, 'lessons/${lesson.id}.md');
      }
    });

    test('unknown ids fail with typed errors', () async {
      await expectLater(
        repository.loadChapter('no-such-chapter'),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.chapterNotFound,
          ),
        ),
      );
      await expectLater(
        repository.loadLessonContent('no-such-lesson'),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.lessonNotFound,
          ),
        ),
      );
    });
  });

  group('search over packaged content', () {
    test('finds lessons containing a word', () async {
      final results = await repository.search('particle');

      expect(results, isNotEmpty);
      expect(
        results.map((result) => result.lesson.id),
        contains('particlesintro'),
      );
      expect(results.first.snippet, isNotEmpty);
    });

    test('is case insensitive and trims the query', () async {
      final upper = await repository.search('  PARTICLES  ');
      final lower = await repository.search('particles');

      expect(upper.map((r) => r.lesson.id), lower.map((r) => r.lesson.id));
      expect(upper, isNotEmpty);
    });

    test('returns no hits for a query that never occurs', () async {
      expect(await repository.search('xylophonemaniac'), isEmpty);
    });
  });

  group('lesson ordering matches the original series', () {
    test('exercises follow their lesson', () async {
      final lessons = await repository.loadLessons();
      final ids = lessons.map((lesson) => lesson.id).toList();

      expect(
        ids.indexOf('stateofbeing'),
        lessThan(ids.indexOf('stateofbeing_ex')),
      );
      expect(
        ids.indexOf('stateofbeing_ex'),
        lessThan(ids.indexOf('particlesintro')),
      );
      expect(ids.indexOf('verbs'), lessThan(ids.indexOf('verbs_ex')));
      expect(ids.indexOf('nounparticles'), lessThan(ids.indexOf('adverbs')));
    });

    test('chapter exposes lessons by id', () async {
      final chapter = await repository.loadChapter('basic-grammar');

      expect(chapter.lessonById('past_tense')!.title, 'Past Tense');
      expect(chapter.lessonById('nope'), isNull);
    });
  });
}
