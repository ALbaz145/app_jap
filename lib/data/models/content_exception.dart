/// Typed errors raised while loading the packaged guide content.
library;

/// The kind of failure that occurred while reading content from assets.
enum ContentErrorKind {
  /// The asset file does not exist in the bundle.
  assetNotFound,

  /// The asset exists but is not valid JSON.
  invalidJson,

  /// The JSON parsed, but it does not match the expected content schema.
  invalidSchema,

  /// The requested chapter id is not present in the index.
  chapterNotFound,

  /// The requested lesson id is not present in any chapter.
  lessonNotFound,
}

/// Error thrown by the content layer. Never swallowed: callers receive it
/// through [Future] errors (surfaced as `AsyncValue.error` in Riverpod).
class ContentException implements Exception {
  const ContentException(this.kind, this.message, {this.path});

  /// What went wrong.
  final ContentErrorKind kind;

  /// Human readable description (never a debug print).
  final String message;

  /// Asset path related to the failure, when known.
  final String? path;

  @override
  String toString() {
    final location = path == null ? '' : ' ($path)';
    return 'ContentException.${kind.name}: $message$location';
  }
}
