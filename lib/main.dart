import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/models/app_theme_mode.dart';
import 'data/providers/settings_providers.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

/// Root widget: wires the Material 3 theme and the go_router configuration
/// into a [MaterialApp.router]. Extracted from `main()` so tests can pump it
/// directly and also exercise the entry point itself.
class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferredThemeMode = ref.watch(themeModeProvider);
    final preferredTextSize = ref.watch(textSizeProvider);
    final textScaleFactor = preferredTextSize.value?.scaleFactor ?? 1.0;
    final themeMode = preferredThemeMode.when(
      data: _toFlutterThemeMode,
      // System appearance is a safe default while preferences load or fail.
      loading: () => ThemeMode.system,
      error: (_, _) => ThemeMode.system,
    );

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) {
        final languageCode = locale?.languageCode;
        if (languageCode == 'en' || languageCode == 'es') {
          return Locale(languageCode!);
        }
        return const Locale('es');
      },
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScaleFactor)),
        child: child ?? const SizedBox.shrink(),
      ),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}

ThemeMode _toFlutterThemeMode(AppThemeMode themeMode) => switch (themeMode) {
  AppThemeMode.system => ThemeMode.system,
  AppThemeMode.light => ThemeMode.light,
  AppThemeMode.dark => ThemeMode.dark,
};
