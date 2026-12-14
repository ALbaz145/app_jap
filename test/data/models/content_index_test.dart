import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/content_exception.dart';
import 'package:app_jap/data/models/content_index.dart';

import '../fakes/content_fixtures.dart';

void main() {
  Map<String, dynamic> decodeIndex() =>
      (jsonDecode(fixtureIndexJson) as Map<String, dynamic>);

  group('ContentIndex.fromJson', () {
    test('parses the fixture index', () {
      final index = ContentIndex.fromJson(decodeIndex());

      expect(index.schemaVersion, 1);
      expect(index.title, 'Fixture Guide');
      expect(index.author, 'Fixture Author');
      expect(index.source, 'https://example.org/grammar');
      expect(index.notice, 'Adapted and modified content.');
      expect(index.license.name, 'CC BY-NC-SA 3.0 US');
      expect(
        index.license.url,
        'https://creativecommons.org/licenses/by-nc-sa/3.0/us/',
      );
      expect(index.chapters, hasLength(1));
      expect(index.chapters.single.id, 'fixture-chapter');
      expect(index.chapters.single.title, 'Fixture Chapter');
      expect(index.chapters.single.order, 1);
      expect(index.chapters.single.file, 'chapters/fixture-chapter.json');
    });

    test('orders chapters by their order field', () {
      final json = decodeIndex();
      json['chapters'] = [
        {'id': 'b', 'title': 'B', 'order': 2, 'file': 'chapters/b.json'},
        {'id': 'a', 'title': 'A', 'order': 1, 'file': 'chapters/a.json'},
      ];

      final index = ContentIndex.fromJson(json);

      expect(index.chapters.map((c) => c.id), ['a', 'b']);
    });

    test('chapterById returns the matching reference or null', () {
      final index = ContentIndex.fromJson(decodeIndex());

      expect(index.chapterById('fixture-chapter'), isNotNull);
      expect(index.chapterById('missing'), isNull);
    });

    test('exposes a stable unmodifiable chapter list', () {
      final index = ContentIndex.fromJson(decodeIndex());

      expect(
        () => index.chapters.add(index.chapters.first),
        throwsUnsupportedError,
      );
    });

    test('rejects a missing title', () {
      final json = decodeIndex()..remove('title');

      expect(
        () => ContentIndex.fromJson(json),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.invalidSchema,
          ),
        ),
      );
    });

    test('rejects a non-positive schema version', () {
      final json = decodeIndex()..['schemaVersion'] = 0;

      expect(
        () => ContentIndex.fromJson(json),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.invalidSchema,
          ),
        ),
      );
    });

    test('rejects a license without url', () {
      final json = decodeIndex();
      json['license'] = {'name': 'CC BY-NC-SA 3.0 US'};

      expect(
        () => ContentIndex.fromJson(json),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.invalidSchema,
          ),
        ),
      );
    });

    test('rejects chapters that are not objects', () {
      final json = decodeIndex()..['chapters'] = ['not-an-object'];

      expect(
        () => ContentIndex.fromJson(json),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.invalidSchema,
          ),
        ),
      );
    });

    test('rejects chapters declared as a map', () {
      final json = decodeIndex()..['chapters'] = {'id': 'x'};

      expect(
        () => ContentIndex.fromJson(json),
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

  group('LicenseInfo', () {
    test('value equality', () {
      const a = LicenseInfo(name: 'A', url: 'https://a.example');
      const b = LicenseInfo(name: 'A', url: 'https://a.example');
      const c = LicenseInfo(name: 'B', url: 'https://a.example');

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a.toJson(), {'name': 'A', 'url': 'https://a.example'});
    });
  });

  group('ChapterRef', () {
    test('value equality and json round trip', () {
      final ref = ChapterRef.fromJson(const {
        'id': 'x',
        'title': 'X',
        'order': 3,
        'file': 'chapters/x.json',
      });

      expect(ref, ChapterRef.fromJson(ref.toJson()));
      expect(ref.hashCode, ChapterRef.fromJson(ref.toJson()).hashCode);
    });

    test('rejects a negative order', () {
      expect(
        () => ChapterRef.fromJson(const {
          'id': 'x',
          'title': 'X',
          'order': -1,
          'file': 'chapters/x.json',
        }),
        throwsA(isA<ContentException>()),
      );
    });
  });
}
