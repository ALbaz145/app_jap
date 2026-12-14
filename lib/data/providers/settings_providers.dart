import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_text_size.dart';
import '../models/app_theme_mode.dart';
import '../repositories/settings_repository.dart';
import '../repositories/shared_preferences_settings_repository.dart';

/// Settings storage used by the app. Override in tests to inject a fake.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SharedPreferencesSettingsRepository(),
);

/// Loads and exposes the preferred theme mode, persisting mutations before
/// publishing them to listeners.
final themeModeProvider =
    AsyncNotifierProvider<ThemeModeNotifier, AppThemeMode>(
      ThemeModeNotifier.new,
    );

final textSizeProvider = AsyncNotifierProvider<TextSizeNotifier, AppTextSize>(
  TextSizeNotifier.new,
);

final furiganaEnabledProvider = AsyncNotifierProvider<FuriganaNotifier, bool>(
  FuriganaNotifier.new,
);

final romajiEnabledProvider = AsyncNotifierProvider<RomajiNotifier, bool>(
  RomajiNotifier.new,
);

class ThemeModeNotifier extends AsyncNotifier<AppThemeMode> {
  AppThemeMode? _currentThemeMode;

  @override
  Future<AppThemeMode> build() async {
    final themeMode = await ref
        .watch(settingsRepositoryProvider)
        .loadThemeMode();
    _currentThemeMode = themeMode;
    return themeMode;
  }

  /// Persists [themeMode] and publishes it once the write succeeds.
  Future<void> setThemeMode(AppThemeMode themeMode) async {
    final current = _currentThemeMode ?? await future;
    if (current == themeMode) return;

    try {
      await ref.read(settingsRepositoryProvider).saveThemeMode(themeMode);
      _currentThemeMode = themeMode;
      state = AsyncData(themeMode);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}

class TextSizeNotifier extends AsyncNotifier<AppTextSize> {
  AppTextSize? _current;

  @override
  Future<AppTextSize> build() async {
    final value = await ref.watch(settingsRepositoryProvider).loadTextSize();
    _current = value;
    return value;
  }

  Future<void> setTextSize(AppTextSize value) async {
    if ((_current ?? await future) == value) return;
    await ref.read(settingsRepositoryProvider).saveTextSize(value);
    _current = value;
    state = AsyncData(value);
  }
}

class FuriganaNotifier extends AsyncNotifier<bool> {
  bool? _current;

  @override
  Future<bool> build() async {
    final value = await ref
        .watch(settingsRepositoryProvider)
        .loadFuriganaEnabled();
    _current = value;
    return value;
  }

  Future<void> setEnabled(bool value) async {
    if ((_current ?? await future) == value) return;
    await ref.read(settingsRepositoryProvider).saveFuriganaEnabled(value);
    _current = value;
    state = AsyncData(value);
  }
}

class RomajiNotifier extends AsyncNotifier<bool> {
  bool? _current;

  @override
  Future<bool> build() async {
    final value = await ref
        .watch(settingsRepositoryProvider)
        .loadRomajiEnabled();
    _current = value;
    return value;
  }

  Future<void> setEnabled(bool value) async {
    if ((_current ?? await future) == value) return;
    await ref.read(settingsRepositoryProvider).saveRomajiEnabled(value);
    _current = value;
    state = AsyncData(value);
  }
}
