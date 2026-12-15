import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/providers/settings_providers.dart';
import 'package:app_jap/features/reader/presentation/markdown_content.dart';
import 'package:app_jap/l10n/app_localizations.dart';

void main() {
  testWidgets('renders responsive tables and horizontally scrollable code', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp('''
| Japanese | Meaning |
| --- | --- |
| 猫 | cat |

```js
console.log('こんにちは');
```
'''),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Japanese'), findsOneWidget);
    expect(find.text('Meaning'), findsOneWidget);
    expect(find.text('猫'), findsOneWidget);
    expect(find.text('cat'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.horizontal,
      ),
      findsNWidgets(2),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SelectableText && widget.style?.fontFamily == 'monospace',
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            (widget.properties.label == 'Code block' ||
                widget.properties.label == 'Markdown table'),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('opens Markdown links through the injected launcher', (
    tester,
  ) async {
    Uri? opened;
    await tester.pumpWidget(
      _testApp(
        'Read the [guide](https://guidetojapanese.org/learn/).',
        linkLauncher: (uri) async {
          opened = uri;
          return true;
        },
      ),
    );
    await tester.pumpAndSettle();

    final linkedText = tester
        .widgetList<SelectableText>(find.byType(SelectableText))
        .firstWhere((text) => _hasRecognizer(text.textSpan));
    _firstRecognizer(linkedText.textSpan)!.onTap!.call();
    await tester.pumpAndSettle();

    expect(opened, Uri.parse('https://guidetojapanese.org/learn/'));
  });
}

Widget _testApp(String markdown, {MarkdownLinkLauncher? linkLauncher}) =>
    ProviderScope(
      overrides: [
        furiganaEnabledProvider.overrideWith(_FuriganaOff.new),
        romajiEnabledProvider.overrideWith(_RomajiOff.new),
      ],
      child: MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            child: MarkdownContent(
              markdown: markdown,
              linkLauncher: linkLauncher,
            ),
          ),
        ),
      ),
    );

class _FuriganaOff extends FuriganaNotifier {
  @override
  Future<bool> build() async => false;
}

class _RomajiOff extends RomajiNotifier {
  @override
  Future<bool> build() async => false;
}

bool _hasRecognizer(InlineSpan? span) {
  if (span is! TextSpan) return false;
  return span.recognizer != null ||
      (span.children?.any(_hasRecognizer) ?? false);
}

TapGestureRecognizer? _firstRecognizer(InlineSpan? span) {
  if (span is! TextSpan) return null;
  final recognizer = span.recognizer;
  if (recognizer is TapGestureRecognizer) return recognizer;
  for (final child in span.children ?? const <InlineSpan>[]) {
    final recognizer = _firstRecognizer(child);
    if (recognizer != null) return recognizer;
  }
  return null;
}
