/// Failure while loading or saving persisted user settings.
final class SettingsException implements Exception {
  const SettingsException({
    required this.message,
    required this.cause,
    required this.stackTrace,
  });

  final String message;
  final Object cause;
  final StackTrace stackTrace;

  @override
  String toString() => 'SettingsException: $message Cause: $cause';
}
