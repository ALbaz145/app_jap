import 'content_exception.dart';

/// License metadata for the bundled guide content.
class LicenseInfo {
  const LicenseInfo({required this.name, required this.url});

  /// Human readable license name, e.g. `CC BY-NC-SA 3.0 US`.
  final String name;

  /// License URL.
  final String url;

  factory LicenseInfo.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final url = json['url'];
    if (name is! String || name.isEmpty || url is! String || url.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'license.name and license.url must be non-empty strings',
      );
    }
    return LicenseInfo(name: name, url: url);
  }

  Map<String, dynamic> toJson() => {'name': name, 'url': url};

  @override
  bool operator ==(Object other) =>
      other is LicenseInfo && other.name == name && other.url == url;

  @override
  int get hashCode => Object.hash(name, url);
}

/// Lightweight chapter reference as declared in `assets/content/index.json`.
class ChapterRef {
  const ChapterRef({
    required this.id,
    required this.title,
    required this.order,
    required this.file,
  });

  final String id;
  final String title;
  final int order;

  /// Path of the chapter file, relative to `assets/content/`.
  final String file;

  factory ChapterRef.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final order = json['order'];
    final file = json['file'];
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.isEmpty ||
        order is! int ||
        order < 0 ||
        file is! String ||
        file.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'chapter entry must declare id, title, order and file',
      );
    }
    return ChapterRef(id: id, title: title, order: order, file: file);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'order': order,
    'file': file,
  };

  @override
  bool operator ==(Object other) =>
      other is ChapterRef &&
      other.id == id &&
      other.title == title &&
      other.order == order &&
      other.file == file;

  @override
  int get hashCode => Object.hash(id, title, order, file);
}

/// Global content metadata parsed from `assets/content/index.json`.
class ContentIndex {
  const ContentIndex({
    required this.schemaVersion,
    required this.title,
    required this.author,
    required this.license,
    required this.source,
    required this.notice,
    required this.chapters,
  });

  final int schemaVersion;
  final String title;
  final String author;
  final LicenseInfo license;

  /// Original guide URL the content was adapted from.
  final String source;

  /// Notice describing that the content was adapted/modified.
  final String notice;

  /// Chapters in display order.
  final List<ChapterRef> chapters;

  factory ContentIndex.fromJson(Map<String, dynamic> json) {
    final schemaVersion = json['schemaVersion'];
    final title = json['title'];
    final author = json['author'];
    final source = json['source'];
    final notice = json['notice'];
    final license = json['license'];
    final chapters = json['chapters'];

    if (schemaVersion is! int || schemaVersion < 1) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'schemaVersion must be a positive integer',
      );
    }
    if (title is! String || title.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'title must be a non-empty string',
      );
    }
    if (author is! String || author.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'author must be a non-empty string',
      );
    }
    if (source is! String || source.isEmpty) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'source must be a non-empty string',
      );
    }
    if (notice is! String) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'notice must be a string',
      );
    }
    if (license is! Map<String, dynamic>) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'license must be an object',
      );
    }
    if (chapters is! List) {
      throw const ContentException(
        ContentErrorKind.invalidSchema,
        'chapters must be a list',
      );
    }

    final chapterRefs = <ChapterRef>[];
    for (final entry in chapters) {
      if (entry is! Map<String, dynamic>) {
        throw const ContentException(
          ContentErrorKind.invalidSchema,
          'each chapter must be an object',
        );
      }
      chapterRefs.add(ChapterRef.fromJson(entry));
    }
    chapterRefs.sort((a, b) => a.order.compareTo(b.order));

    return ContentIndex(
      schemaVersion: schemaVersion,
      title: title,
      author: author,
      license: LicenseInfo.fromJson(license),
      source: source,
      notice: notice,
      chapters: List.unmodifiable(chapterRefs),
    );
  }

  /// Returns the chapter reference with [id], or `null`.
  ChapterRef? chapterById(String id) {
    for (final chapter in chapters) {
      if (chapter.id == id) return chapter;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is ContentIndex &&
      other.schemaVersion == schemaVersion &&
      other.title == title &&
      other.author == author &&
      other.license == license &&
      other.source == source &&
      other.notice == notice;

  @override
  int get hashCode =>
      Object.hash(schemaVersion, title, author, license, source, notice);
}
