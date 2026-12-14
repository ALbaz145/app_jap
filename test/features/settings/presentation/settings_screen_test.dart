import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_jap/data/models/app_theme_mode.dart';
import 'package:app_jap/data/repositories/shared_preferences_settings_repository.dart';
import 'package:app_jap/features/settings/presentation/settings_screen.dart';
import 'package:app_jap/l10n/app_localizations.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpSettingsScreen(
    WidgetTester tester, {
    Locale locale = const Locale('es'),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows localized theme options in Spanish', (tester) async {
    await pumpSettingsScreen(tester);

    expect(find.text('Apariencia'), findsOneWidget);
    expect(find.text('Sistema'), findsOneWidget);
    expect(find.text('Claro'), findsOneWidget);
    expect(find.text('Oscuro'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Acerca de esta guía'), findsOneWidget);
  });

  testWidgets('selecting a theme persists the preference', (tester) async {
    await pumpSettingsScreen(tester);

    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getString(SharedPreferencesSettingsRepository.storageKey),
      AppThemeMode.dark.toJson(),
    );
  });

  testWidgets('persists global text size and Japanese reading toggles', (
    tester,
  ) async {
    await pumpSettingsScreen(tester);

    await tester.tap(find.text('Texto grande'));
    await tester.pumpAndSettle();
    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getString(
        SharedPreferencesSettingsRepository.textSizeStorageKey,
      ),
      'large',
    );

    await tester.drag(find.byType(ListView), const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mostrar furigana cuando esté disponible'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mostrar romaji para kana'));
    await tester.pumpAndSettle();

    expect(
      preferences.getBool(
        SharedPreferencesSettingsRepository.furiganaStorageKey,
      ),
      isTrue,
    );
    expect(
      preferences.getBool(SharedPreferencesSettingsRepository.romajiStorageKey),
      isTrue,
    );
  });

  testWidgets('shows English labels when the app locale is English', (
    tester,
  ) async {
    await pumpSettingsScreen(tester, locale: const Locale('en'));

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
  });
}
