/// Failure while reading or writing persisted progress.
final class ProgressException implements Exception {
  const ProgressException({
    required this.message,
    required this.cause,
    required this.stackTrace,
  });

  final String message;
  final Object cause;
  final StackTrace stackTrace;

  @override
  String toString() => 'ProgressException: $message ($cause)';
}
