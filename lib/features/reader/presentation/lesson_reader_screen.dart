import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/chapter.dart';
import '../../../data/providers/content_providers.dart';
import '../../../data/providers/progress_providers.dart';
import '../../../l10n/app_localizations.dart';
import 'japanese_text.dart';
import 'markdown_content.dart';

/// Displays one lesson and records it as the most recently opened lesson.
class LessonReaderScreen extends ConsumerStatefulWidget {
  const LessonReaderScreen({required this.lessonId, super.key});

  final String lessonId;

  @override
  ConsumerState<LessonReaderScreen> createState() => _LessonReaderScreenState();
}

class _LessonReaderScreenState extends ConsumerState<LessonReaderScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(progressProvider.notifier)
            .setLastOpenedLesson(widget.lessonId)
            .ignore();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lessons = ref.watch(lessonsProvider);
    final progress = ref.watch(progressProvider);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.lesson),
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: lessons.when(
        loading: () => Center(child: Text(l10n.loadingLesson)),
        error: (error, _) =>
            _ReaderMessage(message: l10n.unableToLoadLesson(error.toString())),
        data: (items) {
          Lesson? lesson;
          for (final item in items) {
            if (item.id == widget.lessonId) {
              lesson = item;
              break;
            }
          }
          if (lesson == null) {
            return _ReaderMessage(message: l10n.lessonNotFound);
          }
          final body = ref.watch(lessonContentProvider(widget.lessonId));
          return body.when(
            loading: () => Center(child: Text(l10n.loadingLesson)),
            error: (error, _) => _ReaderMessage(
              message: l10n.unableToLoadLessonContent(error.toString()),
            ),
            data: (markdown) => _LessonBody(
              lesson: lesson!,
              markdown: markdown,
              isCompleted:
                  progress.value?.isLessonCompleted(widget.lessonId) ?? false,
              onCompletionChanged: (completed) async {
                final notifier = ref.read(progressProvider.notifier);
                if (completed) {
                  await notifier.markLessonCompleted(widget.lessonId);
                } else {
                  await notifier.markLessonIncomplete(widget.lessonId);
                }
              },
            ),
          );
        },
      ),
    );
  }
}

class _LessonBody extends StatelessWidget {
  const _LessonBody({
    required this.lesson,
    required this.markdown,
    required this.isCompleted,
    required this.onCompletionChanged,
  });

  final Lesson lesson;
  final String markdown;
  final bool isCompleted;
  final ValueChanged<bool> onCompletionChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        JapaneseText(lesson.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        MarkdownContent(markdown: markdown),
        const SizedBox(height: 24),
        Semantics(
          label: isCompleted ? l10n.markIncomplete : l10n.markCompleted,
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: isCompleted,
            title: Text(isCompleted ? l10n.markIncomplete : l10n.markCompleted),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (value) => onCompletionChanged(value ?? false),
          ),
        ),
      ],
    );
  }
}

class _ReaderMessage extends StatelessWidget {
  const _ReaderMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}
