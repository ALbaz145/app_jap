import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/app_text_size.dart';
import 'package:app_jap/data/models/app_theme_mode.dart';
import 'package:app_jap/data/providers/settings_providers.dart';
import 'package:app_jap/data/repositories/settings_repository.dart';
import 'package:app_jap/main.dart';

class _DeferredSettingsRepository implements SettingsRepository {
  final Completer<AppThemeMode> themeMode = Completer<AppThemeMode>();

  @override
  Future<AppThemeMode> loadThemeMode() => themeMode.future;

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

void main() {
  Future<void> pumpApp(
    WidgetTester tester,
    _DeferredSettingsRepository repository,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
        child: const MainApp(),
      ),
    );
    await tester.pump();
  }

  ThemeMode appThemeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode ??
      ThemeMode.system;

  testWidgets('uses system appearance while loading and applies saved mode', (
    tester,
  ) async {
    final repository = _DeferredSettingsRepository();
    await pumpApp(tester, repository);

    expect(appThemeMode(tester), ThemeMode.system);

    repository.themeMode.complete(AppThemeMode.dark);
    await tester.pumpAndSettle();

    expect(appThemeMode(tester), ThemeMode.dark);
  });

  testWidgets('falls back to system appearance when loading fails', (
    tester,
  ) async {
    final repository = _DeferredSettingsRepository();
    await pumpApp(tester, repository);

    repository.themeMode.completeError(StateError('settings unavailable'));
    await tester.pumpAndSettle();

    expect(appThemeMode(tester), ThemeMode.system);
  });
}
