import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../data/models/chapter.dart';
import '../../../data/providers/content_providers.dart';
import '../../../data/providers/progress_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../reader/presentation/japanese_text.dart';

/// Guide chapters and their lessons, backed by the content and progress providers.
class LessonsScreen extends ConsumerWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(contentIndexProvider);
    final l10n = AppLocalizations.of(context)!;
    return index.when(
      loading: () => Center(child: Text(l10n.loadingLessons)),
      error: (error, _) =>
          _LoadError(message: l10n.unableToLoadGuide(error.toString())),
      data: (contentIndex) {
        if (contentIndex.chapters.isEmpty) {
          return const _EmptyLessons();
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final chapter in contentIndex.chapters)
              _ChapterLessons(chapterId: chapter.id, title: chapter.title),
          ],
        );
      },
    );
  }
}

class _ChapterLessons extends ConsumerWidget {
  const _ChapterLessons({required this.chapterId, required this.title});

  final String chapterId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapter = ref.watch(chapterProvider(chapterId));
    final progress = ref.watch(progressProvider);
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: chapter.when(
          loading: () => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.loadingSection),
          ),
          error: (error, _) => ListTile(
            title: JapaneseText(title),
            subtitle: Text(l10n.unableToLoadSection(error.toString())),
          ),
          data: (chapter) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: JapaneseText(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final lesson in chapter.lessons)
                _LessonTile(
                  lesson: lesson,
                  isCompleted:
                      progress.value?.isLessonCompleted(lesson.id) ?? false,
                  isLastOpened: progress.value?.lastOpenedLessonId == lesson.id,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.isCompleted,
    required this.isLastOpened,
  });

  final Lesson lesson;
  final bool isCompleted;
  final bool isLastOpened;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final status = isCompleted
        ? l10n.completed
        : isLastOpened
        ? l10n.lastOpened
        : lesson.isPractice
        ? l10n.practice
        : l10n.lessonType;
    return Semantics(
      button: true,
      label: '${lesson.title}, $status',
      child: ListTile(
        minVerticalPadding: 8,
        leading: Icon(
          isCompleted ? Icons.check_circle : Icons.article_outlined,
          color: isCompleted ? colorScheme.primary : null,
        ),
        title: JapaneseText(lesson.title),
        subtitle: Text(status),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.lesson(lesson.id)),
      ),
    );
  }
}

class _EmptyLessons extends StatelessWidget {
  const _EmptyLessons();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(AppLocalizations.of(context)!.noLessonsAvailable),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}
