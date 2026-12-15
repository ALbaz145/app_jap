import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/providers/settings_providers.dart';
import '../../../l10n/app_localizations.dart';
import 'japanese_text.dart';

typedef MarkdownLinkLauncher = Future<bool> Function(Uri uri);

/// Renders the Markdown constructs used by the bundled guide.
///
/// Text remains selectable, links are externally launchable, and wide tables
/// and code samples can be scrolled horizontally on narrow screens.
class MarkdownContent extends ConsumerStatefulWidget {
  const MarkdownContent({required this.markdown, this.linkLauncher, super.key});

  final String markdown;

  /// Optional launcher override, primarily useful for widget tests.
  final MarkdownLinkLauncher? linkLauncher;

  @override
  ConsumerState<MarkdownContent> createState() => _MarkdownContentState();
}

class _MarkdownContentState extends ConsumerState<MarkdownContent> {
  final Map<String, TapGestureRecognizer> _linkRecognizers = {};

  @override
  void dispose() {
    for (final recognizer in _linkRecognizers.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _recognizerFor(Uri uri) => _linkRecognizers.putIfAbsent(
    uri.toString(),
    () => TapGestureRecognizer()..onTap = () => unawaited(_openLink(uri)),
  );

  Future<void> _openLink(Uri uri) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final scheme = uri.scheme.toLowerCase();
      if (!uri.hasScheme ||
          !const {'http', 'https', 'mailto', 'tel'}.contains(scheme)) {
        throw const FormatException('Unsupported link scheme');
      }
      final launched =
          await (widget.linkLauncher?.call(uri) ??
              launchUrl(uri, mode: LaunchMode.externalApplication));
      if (!launched && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.unableOpenLink)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.unableOpenLink)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final showFurigana = ref.watch(furiganaEnabledProvider).value ?? false;
    final showRomaji = ref.watch(romajiEnabledProvider).value ?? false;
    final blocks = _parseMarkdown(widget.markdown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final block in blocks)
          _MarkdownBlock(
            block: block,
            showFurigana: showFurigana,
            showRomaji: showRomaji,
            linkRecognizer: _recognizerFor,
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
    required this.linkRecognizer,
  });

  final _MarkdownBlockData block;
  final bool showFurigana;
  final bool showRomaji;
  final TapGestureRecognizer Function(Uri uri) linkRecognizer;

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
    if (block.kind == _BlockKind.table) {
      return _MarkdownTable(
        headers: block.tableHeaders,
        rows: block.tableRows,
        showFurigana: showFurigana,
        showRomaji: showRomaji,
        linkRecognizer: linkRecognizer,
      );
    }
    if (block.kind == _BlockKind.code) {
      return _CodeBlock(block: block.text);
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
            linkColor: theme.colorScheme.primary,
            linkRecognizer: linkRecognizer,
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
          linkColor: theme.colorScheme.primary,
          linkRecognizer: linkRecognizer,
        ),
        semanticsLabel: text,
      ),
    );
  }
}

class _MarkdownTable extends StatelessWidget {
  const _MarkdownTable({
    required this.headers,
    required this.rows,
    required this.showFurigana,
    required this.showRomaji,
    required this.linkRecognizer,
  });

  final List<String> headers;
  final List<List<String>> rows;
  final bool showFurigana;
  final bool showRomaji;
  final TapGestureRecognizer Function(Uri uri) linkRecognizer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    TextSpan cellText(String value, {TextStyle? style}) => _inlineMarkdown(
      value,
      style ?? theme.textTheme.bodyMedium,
      showFurigana: showFurigana,
      showRomaji: showRomaji,
      linkColor: theme.colorScheme.primary,
      linkRecognizer: linkRecognizer,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Semantics(
        label: 'Markdown table',
        container: true,
        explicitChildNodes: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStatePropertyAll(
              theme.colorScheme.surfaceContainerHighest,
            ),
            columns: [
              for (final header in headers)
                DataColumn(
                  label: SelectableText.rich(
                    cellText(
                      header,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
            rows: [
              for (final row in rows)
                DataRow(
                  cells: [
                    for (var index = 0; index < headers.length; index++)
                      DataCell(
                        SelectableText.rich(
                          cellText(index < row.length ? row[index] : ''),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.block});

  final String block;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Semantics(
        label: 'Code block',
        container: true,
        explicitChildNodes: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: SelectableText(
              block,
              maxLines: null,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                height: 1.5,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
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
  table,
  code,
}

class _MarkdownBlockData {
  const _MarkdownBlockData(
    this.kind,
    this.text, {
    this.prefix = '',
    this.tableHeaders = const [],
    this.tableRows = const [],
  });

  final _BlockKind kind;
  final String text;
  final String prefix;
  final List<String> tableHeaders;
  final List<List<String>> tableRows;
}

List<_MarkdownBlockData> _parseMarkdown(String markdown) {
  final result = <_MarkdownBlockData>[];
  final lines = markdown.split('\n');
  var index = 0;
  while (index < lines.length) {
    final trimmed = lines[index].trim();
    if (trimmed.isEmpty) {
      index++;
      continue;
    }
    if (trimmed.startsWith('```')) {
      final codeLines = <String>[];
      index++;
      while (index < lines.length && !lines[index].trim().startsWith('```')) {
        codeLines.add(lines[index]);
        index++;
      }
      if (index < lines.length) {
        index++;
      }
      result.add(_MarkdownBlockData(_BlockKind.code, codeLines.join('\n')));
      continue;
    }
    if (index + 1 < lines.length &&
        lines[index + 1].trim().contains('|') &&
        _isTableSeparator(lines[index + 1])) {
      final headers = _parseTableRow(lines[index]);
      index += 2;
      final rows = <List<String>>[];
      while (index < lines.length && lines[index].trim().contains('|')) {
        rows.add(_parseTableRow(lines[index]));
        index++;
      }
      result.add(
        _MarkdownBlockData(
          _BlockKind.table,
          '',
          tableHeaders: headers,
          tableRows: rows,
        ),
      );
      continue;
    }
    if (RegExp(r'^-{3,}$').hasMatch(trimmed)) {
      result.add(const _MarkdownBlockData(_BlockKind.divider, ''));
      index++;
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
      index++;
      continue;
    }
    if (trimmed.startsWith('>')) {
      result.add(
        _MarkdownBlockData(
          _BlockKind.quote,
          trimmed.replaceFirst(RegExp(r'^>\s?'), ''),
        ),
      );
      index++;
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
      index++;
      continue;
    }
    final bullet = RegExp(r'^[*+-]\s+(.*)$').firstMatch(trimmed);
    if (bullet != null) {
      result.add(
        _MarkdownBlockData(_BlockKind.bullet, bullet.group(1)!, prefix: '•'),
      );
      index++;
      continue;
    }
    result.add(_MarkdownBlockData(_BlockKind.paragraph, trimmed));
    index++;
  }
  return result;
}

bool _isTableSeparator(String line) =>
    RegExp(r'^\s*\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)+\|?\s*$').hasMatch(line);

List<String> _parseTableRow(String line) {
  var value = line.trim();
  if (value.startsWith('|')) value = value.substring(1);
  if (value.endsWith('|')) value = value.substring(0, value.length - 1);
  return value.split('|').map((cell) => cell.trim()).toList();
}

TextSpan _inlineMarkdown(
  String source,
  TextStyle? style, {
  required bool showFurigana,
  required bool showRomaji,
  required Color linkColor,
  required TapGestureRecognizer Function(Uri uri) linkRecognizer,
}) {
  final spans = <InlineSpan>[];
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

  final pattern = RegExp(
    r'(\[[^\]]+\]\([^)]+\)|\*\*.+?\*\*|\*.+?\*|_.+?_|`.+?`)',
  );
  var cursor = 0;
  for (final match in pattern.allMatches(source)) {
    if (match.start > cursor) {
      addDisplayText(source.substring(cursor, match.start));
    }
    final matched = match.group(0)!;
    final link = RegExp(r'^\[([^\]]+)\]\(([^)]+)\)$').firstMatch(matched);
    if (link != null) {
      final uri = Uri.tryParse(link.group(2)!.trim());
      final label = link.group(1)!;
      if (uri != null && uri.hasScheme) {
        final linkStyle = style?.copyWith(
          color: linkColor,
          decoration: TextDecoration.underline,
          height: 1.5,
        );
        spans.add(
          TextSpan(
            style: linkStyle,
            children: japaneseDisplaySpans(
              label,
              style: linkStyle,
              showFurigana: showFurigana,
              showRomaji: showRomaji,
            ),
            recognizer: linkRecognizer(uri),
          ),
        );
      } else {
        addDisplayText(matched);
      }
      cursor = match.end;
      continue;
    }
    final isBold = matched.startsWith('**');
    final isCode = matched.startsWith('`');
    final delimiterLength = isBold || isCode ? 2 : 1;
    final content = matched.substring(
      delimiterLength,
      matched.length - delimiterLength,
    );
    addDisplayText(
      content,
      textStyle: style?.copyWith(
        fontWeight: isBold ? FontWeight.bold : null,
        fontStyle: !isBold && !isCode ? FontStyle.italic : null,
        fontFamily: isCode ? 'monospace' : null,
        backgroundColor: isCode ? const Color(0x14000000) : null,
        height: 1.5,
      ),
    );
    cursor = match.end;
  }
  if (cursor < source.length) addDisplayText(source.substring(cursor));
  return TextSpan(style: style?.copyWith(height: 1.5), children: spans);
}
