import 'content_exception.dart';

/// Whether a lesson is regular content or a practice exercise.
enum LessonType {
  lesson,
  practice;

  /// Parses the `type` field of a lesson entry.
  static LessonType fromJson(Object? value) {
    switch (value) {
      case 'lesson':
        return LessonType.lesson;
      case 'practice':
        return LessonType.practice;
      default:
        throw ContentException(
          ContentErrorKind.invalidSchema,
          'unknown lesson type: $value',
        );
    }
  }

  String toJson() => name;
}

/// A single lesson (or practice exercise) of a chapter.
class Lesson {
  const Lesson({
    required this.id,
    required this.slug,
    required this.title,
    required this.type,
    required this.order,
    required this.file,
    required this.source,
  });

  final String id;
  final String slug;
  final String title;
  final LessonType type;
  final int order;

  /// Path of the Markdown body, relative to `assets/content/`.
  final String file;

  /// Original URL of the lesson.
  final String source;

  /// Practice exercises are `_ex` lessons from the original guide.
  bool get isPractice => type == LessonType.practice;

  factory Lesson.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final slug = json['slug'];
    final title = json['title'];
    final order = json['order'];
    final file = json['file'];
    final source = json['source'];
    if (id is! String || id.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'lesson.id must be a non-empty string',
      );
    }
    if (slug is! String || slug.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'lesson.slug must be a non-empty string',
      );
    }
    if (title is! String || title.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'lesson.title must be a non-empty string',
      );
    }
    if (order is! int || order < 0) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'lesson.order must be a non-negative integer',
      );
    }
    if (file is! String || file.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'lesson.file must be a non-empty string',
      );
    }
    if (source is! String || source.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'lesson.source must be a non-empty string',
      );
    }
    return Lesson(
      id: id,
      slug: slug,
      title: title,
      type: LessonType.fromJson(json['type']),
      order: order,
      file: file,
      source: source,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'slug': slug,
    'title': title,
    'type': type.toJson(),
    'order': order,
    'file': file,
    'source': source,
  };

  @override
  bool operator ==(Object other) =>
      other is Lesson &&
      other.id == id &&
      other.slug == slug &&
      other.title == title &&
      other.type == type &&
      other.order == order &&
      other.file == file &&
      other.source == source;

  @override
  int get hashCode => Object.hash(id, slug, title, type, order, file, source);
}

/// A chapter with its ordered lessons, parsed from
/// `assets/content/chapters/<id>.json`.
class Chapter {
  const Chapter({
    required this.id,
    required this.title,
    required this.order,
    required this.source,
    required this.lessons,
  });

  final String id;
  final String title;
  final int order;

  /// Category URL of the chapter in the original guide.
  final String source;

  /// Lessons in reading order.
  final List<Lesson> lessons;

  factory Chapter.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final order = json['order'];
    final source = json['source'];
    final lessons = json['lessons'];
    if (id is! String || id.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'chapter.id must be a non-empty string',
      );
    }
    if (title is! String || title.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'chapter.title must be a non-empty string',
      );
    }
    if (order is! int || order < 0) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'chapter.order must be a non-negative integer',
      );
    }
    if (source is! String || source.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'chapter.source must be a non-empty string',
      );
    }
    if (lessons is! List) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'chapter.lessons must be a list',
      );
    }

    final parsed = <Lesson>[];
    final seenIds = <String>{};
    for (final entry in lessons) {
      if (entry is! Map<String, dynamic>) {
        throw const ContentException(
          ContentErrorKind.invalidSchema,
          'each lesson must be an object',
        );
      }
      final lesson = Lesson.fromJson(entry);
      if (!seenIds.add(lesson.id)) {
        throw ContentException(
          ContentErrorKind.invalidSchema,
          'duplicate lesson id: ${lesson.id}',
        );
      }
      parsed.add(lesson);
    }
    parsed.sort((a, b) => a.order.compareTo(b.order));

    return Chapter(
      id: id,
      title: title,
      order: order,
      source: source,
      lessons: List.unmodifiable(parsed),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'order': order,
    'source': source,
    'lessons': lessons.map((lesson) => lesson.toJson()).toList(),
  };

  /// Returns the lesson with [id] inside this chapter, or `null`.
  Lesson? lessonById(String id) {
    for (final lesson in lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is Chapter &&
      other.id == id &&
      other.title == title &&
      other.order == order &&
      other.source == source;

  @override
  int get hashCode => Object.hash(id, title, order, source);
}
