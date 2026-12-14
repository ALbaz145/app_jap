import 'package:material_ui/material_ui.dart';

/// Placeholder for the chapter/section list of the guide.
///
/// Real content arrives in a later phase once `assets/content/` exists.
class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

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
            Icon(
              Icons.menu_book_outlined,
              size: 48,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No lessons yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Chapters and sections of the guide will be listed here '
              'once the content is available.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
