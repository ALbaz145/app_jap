/// The user's preferred application theme, independent of Flutter's UI types.
enum AppThemeMode {
  system,
  light,
  dark;

  /// Stable value written to and restored from local storage.
  String toJson() => name;

  /// Restores a theme mode from its persisted JSON scalar.
  ///
  /// Invalid shapes and unknown values are rejected rather than silently
  /// selecting a different preference.
  static AppThemeMode fromJson(Object? json) {
    if (json is! String) {
      throw const FormatException('Theme mode must be a string.');
    }

    return switch (json) {
      'system' => AppThemeMode.system,
      'light' => AppThemeMode.light,
      'dark' => AppThemeMode.dark,
      _ => throw FormatException('Unknown theme mode: $json.'),
    };
  }
}
