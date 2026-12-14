import 'package:material_ui/material_ui.dart';

/// Placeholder for the user's study progress.
///
/// Completed lessons and the last opened lesson will be shown here.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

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
            Icon(Icons.insights_outlined, size: 48, color: colorScheme.primary),
            const SizedBox(height: 16),
            Text('Nothing completed yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Completed lessons and your last opened lesson will appear '
              'here as you work through the guide.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
