import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/app_text_size.dart';
import 'package:app_jap/data/models/app_theme_mode.dart';
import 'package:app_jap/data/providers/settings_providers.dart';
import 'package:app_jap/data/repositories/settings_repository.dart';

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({
    this.themeMode = AppThemeMode.system,
    this.saveError,
  });

  AppThemeMode themeMode;
  AppTextSize textSize = AppTextSize.medium;
  bool furiganaEnabled = false;
  bool romajiEnabled = false;
  Object? saveError;

  @override
  Future<AppThemeMode> loadThemeMode() async => themeMode;

  @override
  Future<AppTextSize> loadTextSize() async => textSize;

  @override
  Future<bool> loadFuriganaEnabled() async => furiganaEnabled;

  @override
  Future<bool> loadRomajiEnabled() async => romajiEnabled;

  @override
  Future<void> saveThemeMode(AppThemeMode themeMode) async {
    final error = saveError;
    if (error != null) throw error;
    this.themeMode = themeMode;
  }

  @override
  Future<void> saveTextSize(AppTextSize textSize) async =>
      this.textSize = textSize;

  @override
  Future<void> saveFuriganaEnabled(bool enabled) async =>
      furiganaEnabled = enabled;

  @override
  Future<void> saveRomajiEnabled(bool enabled) async => romajiEnabled = enabled;
}

void main() {
  ProviderContainer buildContainer(FakeSettingsRepository repository) {
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('loads saved theme mode and publishes persisted updates', () async {
    final repository = FakeSettingsRepository(themeMode: AppThemeMode.light);
    final container = buildContainer(repository);

    expect(await container.read(themeModeProvider.future), AppThemeMode.light);

    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(AppThemeMode.dark);

    expect(container.read(themeModeProvider).requireValue, AppThemeMode.dark);
    expect(repository.themeMode, AppThemeMode.dark);
  });

  test('persists and publishes global reading settings', () async {
    final repository = FakeSettingsRepository();
    final container = buildContainer(repository);

    await container.read(textSizeProvider.future);
    await container.read(furiganaEnabledProvider.future);
    await container.read(romajiEnabledProvider.future);

    await container
        .read(textSizeProvider.notifier)
        .setTextSize(AppTextSize.large);
    await container.read(furiganaEnabledProvider.notifier).setEnabled(true);
    await container.read(romajiEnabledProvider.notifier).setEnabled(true);

    expect(container.read(textSizeProvider).requireValue, AppTextSize.large);
    expect(container.read(furiganaEnabledProvider).requireValue, isTrue);
    expect(container.read(romajiEnabledProvider).requireValue, isTrue);
    expect(repository.textSize, AppTextSize.large);
    expect(repository.furiganaEnabled, isTrue);
    expect(repository.romajiEnabled, isTrue);
  });

  test('exposes loading failures as AsyncError', () async {
    final container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(_FailingLoadRepository()),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(themeModeProvider.future),
      throwsA(isA<StateError>()),
    );
    expect(container.read(themeModeProvider).hasError, isTrue);
  });

  test(
    'reports write failures without publishing the requested mode',
    () async {
      final repository = FakeSettingsRepository()
        ..saveError = StateError('disk');
      final container = buildContainer(repository);
      await container.read(themeModeProvider.future);

      await expectLater(
        container
            .read(themeModeProvider.notifier)
            .setThemeMode(AppThemeMode.dark),
        throwsA(isA<StateError>()),
      );
      expect(container.read(themeModeProvider).hasError, isTrue);
      expect(repository.themeMode, AppThemeMode.system);
    },
  );
}

class _FailingLoadRepository implements SettingsRepository {
  @override
  Future<AppThemeMode> loadThemeMode() async => throw StateError('load failed');

  @override
  Future<AppTextSize> loadTextSize() async => AppTextSize.medium;

  @override
  Future<bool> loadFuriganaEnabled() async => false;

  @override
  Future<bool> loadRomajiEnabled() async => false;

  @override
  Future<void> saveThemeMode(AppThemeMode themeMode) async {}

  @override
  Future<void> saveTextSize(AppTextSize textSize) async {}

  @override
  Future<void> saveFuriganaEnabled(bool enabled) async {}

  @override
  Future<void> saveRomajiEnabled(bool enabled) async {}
}
