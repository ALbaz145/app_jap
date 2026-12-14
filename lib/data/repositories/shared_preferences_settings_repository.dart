import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_text_size.dart';
import '../models/app_theme_mode.dart';
import '../models/settings_exception.dart';
import 'settings_repository.dart';

/// SharedPreferences-backed storage for user settings.
class SharedPreferencesSettingsRepository implements SettingsRepository {
  factory SharedPreferencesSettingsRepository({
    SharedPreferences? preferences,
  }) => SharedPreferencesSettingsRepository._(preferences);

  SharedPreferencesSettingsRepository._(this._preferences);

  static const storageKey = 'app_theme_mode';
  static const textSizeStorageKey = 'app_text_size';
  static const furiganaStorageKey = 'app_furigana_enabled';
  static const romajiStorageKey = 'app_romaji_enabled';

  final SharedPreferences? _preferences;

  Future<SharedPreferences> get _store async =>
      _preferences ?? await SharedPreferences.getInstance();

  @override
  Future<AppThemeMode> loadThemeMode() async {
    try {
      final value = (await _store).getString(storageKey);
      if (value == null) return AppThemeMode.system;
      return AppThemeMode.fromJson(value);
    } catch (error, stackTrace) {
      throw SettingsException(
        message: 'Could not load the saved theme mode.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> saveThemeMode(AppThemeMode themeMode) async {
    try {
      final saved = await (await _store).setString(
        storageKey,
        themeMode.toJson(),
      );
      if (!saved) {
        throw StateError('SharedPreferences rejected the theme mode write.');
      }
    } catch (error, stackTrace) {
      throw SettingsException(
        message: 'Could not save the selected theme mode.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<AppTextSize> loadTextSize() async {
    try {
      final value = (await _store).getString(textSizeStorageKey);
      if (value == null) return AppTextSize.medium;
      return AppTextSize.fromJson(value);
    } catch (error, stackTrace) {
      throw SettingsException(
        message: 'Could not load the saved text size.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> saveTextSize(AppTextSize textSize) async {
    try {
      final saved = await (await _store).setString(
        textSizeStorageKey,
        textSize.toJson(),
      );
      if (!saved) throw StateError('SharedPreferences rejected the text size.');
    } catch (error, stackTrace) {
      throw SettingsException(
        message: 'Could not save the selected text size.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<bool> loadFuriganaEnabled() async {
    try {
      return (await _store).getBool(furiganaStorageKey) ?? false;
    } catch (error, stackTrace) {
      throw SettingsException(
        message: 'Could not load the furigana preference.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> saveFuriganaEnabled(bool enabled) async =>
      _saveBool(furiganaStorageKey, enabled, 'furigana');

  @override
  Future<bool> loadRomajiEnabled() async {
    try {
      return (await _store).getBool(romajiStorageKey) ?? false;
    } catch (error, stackTrace) {
      throw SettingsException(
        message: 'Could not load the romaji preference.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> saveRomajiEnabled(bool enabled) async =>
      _saveBool(romajiStorageKey, enabled, 'romaji');

  Future<void> _saveBool(String key, bool value, String preference) async {
    try {
      final saved = await (await _store).setBool(key, value);
      if (!saved) {
        throw StateError('SharedPreferences rejected the $preference setting.');
      }
    } catch (error, stackTrace) {
      throw SettingsException(
        message: 'Could not save the $preference preference.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }
}
