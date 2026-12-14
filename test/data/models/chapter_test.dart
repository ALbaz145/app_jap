import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/chapter.dart';
import 'package:app_jap/data/models/content_exception.dart';

import '../fakes/content_fixtures.dart';

void main() {
  Map<String, dynamic> decodeChapter() =>
      (jsonDecode(fixtureChapterJson) as Map<String, dynamic>);

  group('Chapter.fromJson', () {
    test('parses the fixture chapter', () {
      final chapter = Chapter.fromJson(decodeChapter());

      expect(chapter.id, 'fixture-chapter');
      expect(chapter.title, 'Fixture Chapter');
      expect(chapter.order, 1);
      expect(chapter.source, 'https://example.org/category/fixture');
      expect(chapter.lessons, hasLength(3));
      expect(chapter.lessons.map((l) => l.id), ['first', 'second', 'first_ex']);
    });

    test('classifies practice lessons', () {
      final chapter = Chapter.fromJson(decodeChapter());
      final practice = chapter.lessonById('first_ex')!;
      final lesson = chapter.lessonById('first')!;

      expect(practice.type, LessonType.practice);
      expect(practice.isPractice, isTrue);
      expect(lesson.type, LessonType.lesson);
      expect(lesson.isPractice, isFalse);
    });

    test('round trips through toJson', () {
      final chapter = Chapter.fromJson(decodeChapter());

      expect(Chapter.fromJson(chapter.toJson()), chapter);
      expect(chapter.toJson()['lessons'], hasLength(3));
    });

    test('exposes value equality', () {
      final a = Chapter.fromJson(decodeChapter());
      final b = Chapter.fromJson(decodeChapter());

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('lessonById finds lessons or returns null', () {
      final chapter = Chapter.fromJson(decodeChapter());

      expect(chapter.lessonById('second')!.slug, 'second');
      expect(chapter.lessonById('nope'), isNull);
    });

    test('rejects duplicate lesson ids', () {
      final json = decodeChapter();
      final lessons = json['lessons'] as List;
      json['lessons'] = [
        lessons.first,
        Map<String, dynamic>.from(lessons.first as Map),
      ];

      expect(
        () => Chapter.fromJson(json),
        throwsA(
          isA<ContentException>()
              .having((e) => e.kind, 'kind', ContentErrorKind.invalidSchema)
              .having(
                (e) => e.message,
                'message',
                contains('duplicate lesson id'),
              ),
        ),
      );
    });

    test('rejects an unknown lesson type', () {
      final json = decodeChapter();
      final lessons = List<Map<String, dynamic>>.from(
        (json['lessons'] as List).cast<Map<String, dynamic>>(),
      );
      lessons.first['type'] = 'quiz';
      json['lessons'] = lessons;

      expect(
        () => Chapter.fromJson(json),
        throwsA(
          isA<ContentException>()
              .having((e) => e.kind, 'kind', ContentErrorKind.invalidSchema)
              .having(
                (e) => e.message,
                'message',
                contains('unknown lesson type'),
              ),
        ),
      );
    });

    test('rejects a lesson without a source', () {
      final json = decodeChapter();
      final lessons = List<Map<String, dynamic>>.from(
        (json['lessons'] as List).cast<Map<String, dynamic>>(),
      );
      lessons.first.remove('source');
      json['lessons'] = lessons;

      expect(
        () => Chapter.fromJson(json),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.invalidSchema,
          ),
        ),
      );
    });

    test('rejects a chapter without lessons', () {
      final json = decodeChapter()..['lessons'] = 'none';

      expect(
        () => Chapter.fromJson(json),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.invalidSchema,
          ),
        ),
      );
    });

    test('rejects a chapter without a source', () {
      final json = decodeChapter()..remove('source');

      expect(
        () => Chapter.fromJson(json),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.invalidSchema,
          ),
        ),
      );
    });

    test('rejects non-object lesson entries', () {
      final json = decodeChapter()..['lessons'] = ['first'];

      expect(
        () => Chapter.fromJson(json),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.invalidSchema,
          ),
        ),
      );
    });
  });

  group('Lesson', () {
    test('value equality and json round trip', () {
      final lesson = Lesson.fromJson(const {
        'id': 'x',
        'slug': 'x',
        'title': 'X',
        'type': 'lesson',
        'order': 1,
        'file': 'lessons/x.md',
        'source': 'https://example.org/x',
      });

      expect(lesson, Lesson.fromJson(lesson.toJson()));
      expect(lesson.hashCode, Lesson.fromJson(lesson.toJson()).hashCode);
      expect(lesson.toJson()['type'], 'lesson');
    });

    test('rejects a lesson without a title', () {
      expect(
        () => Lesson.fromJson(const {
          'id': 'x',
          'slug': 'x',
          'title': '',
          'type': 'lesson',
          'order': 1,
          'file': 'lessons/x.md',
          'source': 'https://example.org/x',
        }),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.invalidSchema,
          ),
        ),
      );
    });

    test('rejects a negative order', () {
      expect(
        () => Lesson.fromJson(const {
          'id': 'x',
          'slug': 'x',
          'title': 'X',
          'type': 'lesson',
          'order': -1,
          'file': 'lessons/x.md',
          'source': 'https://example.org/x',
        }),
        throwsA(isA<ContentException>()),
      );
    });
  });

  group('LessonType', () {
    test('parses known values', () {
      expect(LessonType.fromJson('lesson'), LessonType.lesson);
      expect(LessonType.fromJson('practice'), LessonType.practice);
    });

    test('serializes to its name', () {
      expect(LessonType.lesson.toJson(), 'lesson');
      expect(LessonType.practice.toJson(), 'practice');
    });

    test('rejects unknown values', () {
      expect(
        () => LessonType.fromJson('quiz'),
        throwsA(
          isA<ContentException>()
              .having((e) => e.kind, 'kind', ContentErrorKind.invalidSchema)
              .having(
                (e) => e.message,
                'message',
                contains('unknown lesson type'),
              ),
        ),
      );
    });
  });
}
