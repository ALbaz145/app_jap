import '../models/app_text_size.dart';
import '../models/app_theme_mode.dart';

/// Loads and persists user-facing application settings.
abstract interface class SettingsRepository {
  /// Returns [AppThemeMode.system] when no preference has been saved yet.
  Future<AppThemeMode> loadThemeMode();

  /// Persists the user's selected theme mode.
  Future<void> saveThemeMode(AppThemeMode themeMode);

  /// Returns [AppTextSize.medium] when no preference has been saved yet.
  Future<AppTextSize> loadTextSize();

  /// Persists the global text size preference.
  Future<void> saveTextSize(AppTextSize textSize);

  /// Returns false when no preference has been saved yet.
  Future<bool> loadFuriganaEnabled();

  /// Persists whether furigana annotations should be displayed.
  Future<void> saveFuriganaEnabled(bool enabled);

  /// Returns false when no preference has been saved yet.
  Future<bool> loadRomajiEnabled();

  /// Persists whether kana should be displayed as romaji.
  Future<void> saveRomajiEnabled(bool enabled);
}
