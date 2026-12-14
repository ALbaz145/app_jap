import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/content_providers.dart';
import '../../../data/providers/progress_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../reader/presentation/japanese_text.dart';

/// Summarizes completed lessons and the most recently opened lesson.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final lessons = ref.watch(lessonsProvider);
    final l10n = AppLocalizations.of(context)!;
    if (progress.isLoading || lessons.isLoading) {
      return Center(child: Text(l10n.loadingProgress));
    }
    if (progress.hasError || lessons.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.unableToLoadProgress),
        ),
      );
    }
    final current = progress.value;
    final allLessons = lessons.value ?? const [];
    if (current == null) return const SizedBox.shrink();
    String titleFor(String? id) {
      if (id == null) return l10n.none;
      for (final lesson in allLessons) {
        if (lesson.id == id) return lesson.title;
      }
      return id;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.bookmark_outline),
            title: Text(l10n.lastOpened),
            subtitle: JapaneseText(titleFor(current.lastOpenedLessonId)),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: Text(l10n.completedLessons),
            subtitle: Text(
              l10n.completedCount(
                current.completedLessonIds.length,
                allLessons.length,
              ),
            ),
          ),
        ),
        if (current.completedLessonIds.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
            child: Text(
              l10n.completedHeading,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          for (final lesson in allLessons)
            if (current.isLessonCompleted(lesson.id))
              ListTile(
                leading: const Icon(Icons.check_circle),
                title: JapaneseText(lesson.title),
              ),
        ],
        if (current.completedLessonIds.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(l10n.completeLessonHint),
          ),
      ],
    );
  }
}
