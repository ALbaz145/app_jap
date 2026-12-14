import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/chapter.dart';
import '../models/content_exception.dart';
import '../models/content_index.dart';
import '../models/lesson_search_result.dart';
import 'content_repository.dart';

/// [ContentRepository] backed by the assets declared in `pubspec.yaml`.
///
/// Everything is cached in memory after the first read: the index, every
/// chapter and every lesson body.
class AssetContentRepository implements ContentRepository {
  AssetContentRepository({
    AssetBundle? bundle,
    this.assetRoot = 'assets/content',
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Prefix prepended to every relative content path.
  final String assetRoot;

  ContentIndex? _index;
  final Map<String, Chapter> _chapters = {};
  final Map<String, String> _lessonBodies = {};
  Map<String, _LessonLocation>? _lessonLocations;

  String _path(String relative) => '$assetRoot/$relative';

  Future<String> _readAsset(String relative) async {
    final path = _path(relative);
    try {
      return await _bundle.loadString(path);
    } on ContentException {
      rethrow;
    } on FlutterError catch (error) {
      throw ContentException(
        ContentErrorKind.assetNotFound,
        'asset could not be loaded: ${error.message}',
        path: path,
      );
    } on Exception catch (error) {
      throw ContentException(
        ContentErrorKind.assetNotFound,
        'asset could not be loaded: $error',
        path: path,
      );
    }
  }

  Future<Map<String, dynamic>> _readJson(String relative) async {
    final path = _path(relative);
    final raw = await _readAsset(relative);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw ContentException(
          ContentErrorKind.invalidJson,
          'expected a JSON object',
          path: path,
        );
      }
      return decoded;
    } on FormatException catch (error) {
      throw ContentException(
        ContentErrorKind.invalidJson,
        'malformed JSON: ${error.message}',
        path: path,
      );
    }
  }

  @override
  Future<ContentIndex> loadIndex() async {
    final cached = _index;
    if (cached != null) return cached;
    final index = ContentIndex.fromJson(await _readJson('index.json'));
    _index = index;
    return index;
  }

  @override
  Future<Chapter> loadChapter(String chapterId) async {
    final cached = _chapters[chapterId];
    if (cached != null) return cached;
    final index = await loadIndex();
    final ref = index.chapterById(chapterId);
    if (ref == null) {
      throw ContentException(
        ContentErrorKind.chapterNotFound,
        'unknown chapter id: $chapterId',
      );
    }
    final chapter = Chapter.fromJson(await _readJson(ref.file));
    if (chapter.id != ref.id) {
      throw ContentException(
        ContentErrorKind.invalidSchema,
        'chapter file "${ref.file}" declares id "${chapter.id}" instead of "${ref.id}"',
        path: ref.file,
      );
    }
    _chapters[chapterId] = chapter;
    return chapter;
  }

  Future<Map<String, _LessonLocation>> _resolveLessons() async {
    final cached = _lessonLocations;
    if (cached != null) return cached;
    final index = await loadIndex();
    final locations = <String, _LessonLocation>{};
    for (final ref in index.chapters) {
      final chapter = await loadChapter(ref.id);
      for (final lesson in chapter.lessons) {
        final existing = locations[lesson.id];
        if (existing != null) {
          throw ContentException(
            ContentErrorKind.invalidSchema,
            'lesson id "${lesson.id}" is declared in chapters '
            '"${existing.chapterId}" and "${chapter.id}"',
          );
        }
        locations[lesson.id] = _LessonLocation(
          chapterId: chapter.id,
          lesson: lesson,
        );
      }
    }
    final unmodifiable = Map<String, _LessonLocation>.unmodifiable(locations);
    _lessonLocations = unmodifiable;
    return unmodifiable;
  }

  @override
  Future<List<Lesson>> loadLessons() async {
    final index = await loadIndex();
    final lessons = <Lesson>[];
    // chapters keep their index order; lessons inside each chapter are sorted
    for (final ref in index.chapters) {
      final chapter = await loadChapter(ref.id);
      lessons.addAll(chapter.lessons);
    }
    return List.unmodifiable(lessons);
  }

  @override
  Future<String> loadLessonContent(String lessonId) async {
    final cached = _lessonBodies[lessonId];
    if (cached != null) return cached;
    final locations = await _resolveLessons();
    final location = locations[lessonId];
    if (location == null) {
      throw ContentException(
        ContentErrorKind.lessonNotFound,
        'unknown lesson id: $lessonId',
      );
    }
    final body = await _readAsset(location.lesson.file);
    if (body.trim().isEmpty) {
      throw ContentException(
        ContentErrorKind.invalidSchema,
        'lesson body is empty',
        path: _path(location.lesson.file),
      );
    }
    _lessonBodies[lessonId] = body;
    return body;
  }

  @override
  Future<List<LessonSearchResult>> search(String query) async {
    final needle = query.trim();
    if (needle.isEmpty) return const [];
    final lowercaseNeedle = needle.toLowerCase();
    final results = <LessonSearchResult>[];
    for (final lesson in await loadLessons()) {
      final body = await loadLessonContent(lesson.id);
      final match = body.toLowerCase().indexOf(lowercaseNeedle);
      if (match < 0) continue;
      results.add(
        LessonSearchResult(
          lesson: lesson,
          snippet: _snippetAround(body, match, needle.length),
        ),
      );
    }
    return List.unmodifiable(results);
  }

  static const int _contextRadius = 40;

  static String _snippetAround(String body, int matchStart, int matchLength) {
    final start = matchStart > _contextRadius ? matchStart - _contextRadius : 0;
    final requestedEnd = matchStart + matchLength + _contextRadius;
    final end = requestedEnd > body.length ? body.length : requestedEnd;
    final slice = body.substring(start, end);
    final collapsed = slice.replaceAll(RegExp(r'\s+'), ' ').trim();
    final prefix = start > 0 ? '…' : '';
    final suffix = end < body.length ? '…' : '';
    return '$prefix$collapsed$suffix';
  }
}

class _LessonLocation {
  const _LessonLocation({required this.chapterId, required this.lesson});

  final String chapterId;
  final Lesson lesson;
}
