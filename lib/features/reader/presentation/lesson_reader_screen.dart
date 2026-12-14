import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/chapter.dart';
import '../../../data/providers/content_providers.dart';
import '../../../data/providers/progress_providers.dart';
import '../../../data/providers/settings_providers.dart';
import '../../../l10n/app_localizations.dart';
import 'japanese_text.dart';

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
                if (completed) {
                  await ref
                      .read(progressProvider.notifier)
                      .markLessonCompleted(widget.lessonId);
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        JapaneseText(lesson.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        MarkdownContent(markdown: markdown),
        const SizedBox(height: 24),
        Semantics(
          label: AppLocalizations.of(context)!.markCompleted,
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: isCompleted,
            title: Text(AppLocalizations.of(context)!.markCompleted),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: isCompleted
                ? null
                : (value) => onCompletionChanged(value ?? false),
          ),
        ),
      ],
    );
  }
}

/// A lightweight Markdown renderer for the headings, lists, quotes, and
/// emphasis used by the bundled guide. Each text block remains selectable.
class MarkdownContent extends ConsumerWidget {
  const MarkdownContent({required this.markdown, super.key});

  final String markdown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showFurigana = ref.watch(furiganaEnabledProvider).value ?? false;
    final showRomaji = ref.watch(romajiEnabledProvider).value ?? false;
    final blocks = _parseMarkdown(markdown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final block in blocks)
          _MarkdownBlock(
            block: block,
            showFurigana: showFurigana,
            showRomaji: showRomaji,
          ),
      ],
    );
  }
}

class _MarkdownBlock extends StatelessWidget {
  const _MarkdownBlock({
    required this.block,
    required this.showFurigana,
    required this.showRomaji,
  });

  final _MarkdownBlockData block;
  final bool showFurigana;
  final bool showRomaji;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = switch (block.kind) {
      _BlockKind.heading1 => theme.textTheme.headlineSmall,
      _BlockKind.heading2 => theme.textTheme.titleLarge,
      _BlockKind.heading3 => theme.textTheme.titleMedium,
      _ => theme.textTheme.bodyLarge,
    };
    if (block.kind == _BlockKind.divider) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Divider(),
      );
    }
    if (block.kind == _BlockKind.quote) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          border: Border(
            left: BorderSide(color: theme.colorScheme.primary, width: 3),
          ),
        ),
        child: SelectableText.rich(
          _inlineMarkdown(
            block.text,
            baseStyle,
            showFurigana: showFurigana,
            showRomaji: showRomaji,
          ),
          semanticsLabel: block.text,
        ),
      );
    }
    final text =
        block.kind == _BlockKind.bullet || block.kind == _BlockKind.numbered
        ? '${block.prefix} ${block.text}'
        : block.text;
    return Padding(
      padding: EdgeInsets.only(
        top: block.kind == _BlockKind.paragraph ? 3 : 8,
        bottom: block.kind == _BlockKind.paragraph ? 8 : 4,
      ),
      child: SelectableText.rich(
        _inlineMarkdown(
          text,
          baseStyle,
          showFurigana: showFurigana,
          showRomaji: showRomaji,
        ),
        semanticsLabel: text,
      ),
    );
  }
}

enum _BlockKind {
  heading1,
  heading2,
  heading3,
  paragraph,
  quote,
  bullet,
  numbered,
  divider,
}

class _MarkdownBlockData {
  const _MarkdownBlockData(this.kind, this.text, {this.prefix = ''});

  final _BlockKind kind;
  final String text;
  final String prefix;
}

List<_MarkdownBlockData> _parseMarkdown(String markdown) {
  final result = <_MarkdownBlockData>[];
  for (final rawLine in markdown.split('\n')) {
    final line = rawLine.trimRight();
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;
    if (RegExp(r'^-{3,}$').hasMatch(trimmed)) {
      result.add(const _MarkdownBlockData(_BlockKind.divider, ''));
      continue;
    }
    final heading = RegExp(r'^(#{1,3})\s+(.*)$').firstMatch(trimmed);
    if (heading != null) {
      final kind = switch (heading.group(1)!.length) {
        1 => _BlockKind.heading1,
        2 => _BlockKind.heading2,
        _ => _BlockKind.heading3,
      };
      result.add(_MarkdownBlockData(kind, heading.group(2)!));
      continue;
    }
    if (trimmed.startsWith('>')) {
      result.add(
        _MarkdownBlockData(
          _BlockKind.quote,
          trimmed.replaceFirst(RegExp(r'^>\s?'), ''),
        ),
      );
      continue;
    }
    final numbered = RegExp(r'^(\d+\.)\s+(.*)$').firstMatch(trimmed);
    if (numbered != null) {
      result.add(
        _MarkdownBlockData(
          _BlockKind.numbered,
          numbered.group(2)!,
          prefix: numbered.group(1)!,
        ),
      );
      continue;
    }
    final bullet = RegExp(r'^[*+-]\s+(.*)$').firstMatch(trimmed);
    if (bullet != null) {
      result.add(
        _MarkdownBlockData(_BlockKind.bullet, bullet.group(1)!, prefix: '•'),
      );
      continue;
    }
    result.add(_MarkdownBlockData(_BlockKind.paragraph, trimmed));
  }
  return result;
}

TextSpan _inlineMarkdown(
  String source,
  TextStyle? style, {
  required bool showFurigana,
  required bool showRomaji,
}) {
  final spans = <InlineSpan>[];
  final pattern = RegExp(r'(\*\*.+?\*\*|\*.+?\*|_.+?_|`.+?`)');
  void addDisplayText(String text, {TextStyle? textStyle}) {
    spans.addAll(
      japaneseDisplaySpans(
        text,
        style: textStyle,
        showFurigana: showFurigana,
        showRomaji: showRomaji,
      ),
    );
  }

  var cursor = 0;
  for (final match in pattern.allMatches(source)) {
    if (match.start > cursor) {
      addDisplayText(source.substring(cursor, match.start));
    }
    final matched = match.group(0)!;
    final isBold = matched.startsWith('**');
    final isCode = matched.startsWith('`');
    final content = matched.substring(
      isBold || isCode ? 2 : 1,
      matched.length - (isBold || isCode ? 2 : 1),
    );
    addDisplayText(
      content,
      textStyle: style?.copyWith(
        fontWeight: isBold ? FontWeight.bold : null,
        fontStyle: !isBold && !isCode ? FontStyle.italic : null,
        fontFamily: isCode ? 'monospace' : null,
        backgroundColor: isCode ? const Color(0x14000000) : null,
      ),
    );
    cursor = match.end;
  }
  if (cursor < source.length) addDisplayText(source.substring(cursor));
  return TextSpan(style: style?.copyWith(height: 1.5), children: spans);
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
