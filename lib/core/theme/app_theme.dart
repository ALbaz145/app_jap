import 'package:material_ui/material_ui.dart';

/// Central definition of the app's Material 3 themes.
///
/// The palette is derived from a single seed color so light and dark modes
/// stay visually consistent. Line height is raised on body text so Japanese
/// passages remain readable (furigana/romaji support will build on this).
abstract final class AppTheme {
  static const String fontFamily = 'Noto Sans JP';

  /// Seed used by [ColorScheme.fromSeed] for both brightness modes.
  static const Color seedColor = Color(0xFF3F51B5);

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    final base = Typography.material2021(platform: TargetPlatform.android)
        .englishLike;
    final textTheme = base.apply(
      fontFamily: fontFamily,
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: textTheme.copyWith(
        bodyLarge: textTheme.bodyLarge?.copyWith(height: 1.5),
        bodyMedium: textTheme.bodyMedium?.copyWith(height: 1.5),
        bodySmall: textTheme.bodySmall?.copyWith(height: 1.5),
        titleMedium: textTheme.titleMedium?.copyWith(height: 1.4),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.secondaryContainer,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
      ),
    );
  }
}
