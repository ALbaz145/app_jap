import 'package:material_ui/material_ui.dart';

/// Placeholder for app preferences (theme, text size, furigana/romaji).
///
/// The controls themselves are implemented in a later phase.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.settings_outlined, size: 48, color: colorScheme.primary),
            const SizedBox(height: 16),
            Text('Preferences', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Theme, text size and furigana/romaji options will be '
              'available here in a later phase.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
