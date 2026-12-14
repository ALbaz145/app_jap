import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_jap/data/models/app_text_size.dart';
import 'package:app_jap/data/models/app_theme_mode.dart';
import 'package:app_jap/data/models/settings_exception.dart';
import 'package:app_jap/data/repositories/shared_preferences_settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferencesSettingsRepository> buildRepository() async {
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesSettingsRepository(preferences: preferences);
  }

  test('defaults to system when no preference has been saved', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = await buildRepository();

    expect(await repository.loadThemeMode(), AppThemeMode.system);
    expect(await repository.loadTextSize(), AppTextSize.medium);
    expect(await repository.loadFuriganaEnabled(), isFalse);
    expect(await repository.loadRomajiEnabled(), isFalse);
  });

  test('persists and restores the selected theme mode', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = await buildRepository();

    await repository.saveThemeMode(AppThemeMode.dark);

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getString(SharedPreferencesSettingsRepository.storageKey),
      'dark',
    );
    expect(await repository.loadThemeMode(), AppThemeMode.dark);
  });

  test(
    'reports invalid persisted strings instead of silently resetting',
    () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesSettingsRepository.storageKey: 'sepia',
      });
      final repository = await buildRepository();

      await expectLater(
        repository.loadThemeMode(),
        throwsA(isA<SettingsException>()),
      );
    },
  );

  test('persists and restores reading preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = await buildRepository();

    await repository.saveTextSize(AppTextSize.large);
    await repository.saveFuriganaEnabled(true);
    await repository.saveRomajiEnabled(true);

    expect(await repository.loadTextSize(), AppTextSize.large);
    expect(await repository.loadFuriganaEnabled(), isTrue);
    expect(await repository.loadRomajiEnabled(), isTrue);
  });

  test('uses the medium default for an unknown text-size string', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesSettingsRepository.textSizeStorageKey: 'enormous',
    });
    final repository = await buildRepository();

    expect(await repository.loadTextSize(), AppTextSize.medium);
  });

  test('reports invalid persisted types for all preference kinds', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesSettingsRepository.storageKey: true,
    });
    var repository = await buildRepository();
    await expectLater(
      repository.loadThemeMode(),
      throwsA(
        isA<SettingsException>()
            .having((error) => error.message, 'message', contains('theme'))
            .having((error) => error.cause, 'cause', isA<TypeError>())
            .having((error) => error.stackTrace, 'stackTrace', isNotNull),
      ),
    );

    SharedPreferences.setMockInitialValues({
      SharedPreferencesSettingsRepository.textSizeStorageKey: true,
    });
    repository = await buildRepository();
    await expectLater(
      repository.loadTextSize(),
      throwsA(isA<SettingsException>()),
    );

    SharedPreferences.setMockInitialValues({
      SharedPreferencesSettingsRepository.furiganaStorageKey: 'yes',
    });
    repository = await buildRepository();
    await expectLater(
      repository.loadFuriganaEnabled(),
      throwsA(isA<SettingsException>()),
    );

    SharedPreferences.setMockInitialValues({
      SharedPreferencesSettingsRepository.romajiStorageKey: 'yes',
    });
    repository = await buildRepository();
    await expectLater(
      repository.loadRomajiEnabled(),
      throwsA(isA<SettingsException>()),
    );
  });

  test('persists each setting under its own storage key', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = await buildRepository();

    await repository.saveThemeMode(AppThemeMode.light);
    await repository.saveTextSize(AppTextSize.small);
    await repository.saveFuriganaEnabled(true);
    await repository.saveRomajiEnabled(false);

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getString(SharedPreferencesSettingsRepository.storageKey),
      'light',
    );
    expect(
      preferences.getString(
        SharedPreferencesSettingsRepository.textSizeStorageKey,
      ),
      'small',
    );
    expect(
      preferences.getBool(
        SharedPreferencesSettingsRepository.furiganaStorageKey,
      ),
      isTrue,
    );
    expect(
      preferences.getBool(SharedPreferencesSettingsRepository.romajiStorageKey),
      isFalse,
    );
  });
}
