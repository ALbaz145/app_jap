import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/providers/settings_providers.dart';
import 'package:app_jap/features/reader/presentation/japanese_text.dart';
import 'package:app_jap/l10n/app_localizations.dart';

void main() {
  group('kanaToRomaji', () {
    test(
      'converts hiragana, katakana, digraphs, gemination, and long vowels',
      () {
        expect(kanaToRomaji('こんにちは'), 'konnichiha');
        expect(kanaToRomaji('カタカナ'), 'katakana');
        expect(kanaToRomaji('がっこう'), 'gakkou');
        expect(kanaToRomaji('きょう'), 'kyou');
        expect(kanaToRomaji('ティッシュ'), 'tisshu');
        expect(kanaToRomaji('ファイル'), 'fairu');
      },
    );

    test('preserves unannotated kanji and non-kana text explicitly', () {
      expect(kanaToRomaji('日本語を勉強します'), "日本語o勉強shimasu");
    });
  });

  test('supports the authored 《》 ruby notation', () {
    final spans = japaneseDisplaySpans(
      '漢字《かんじ》',
      style: const TextStyle(fontSize: 16),
      showFurigana: true,
      showRomaji: false,
    );

    expect(spans, hasLength(1));
    final ruby = spans.single as WidgetSpan;
    final annotation = ruby.child as Column;
    expect((annotation.children.first as Text).data, 'かんじ');
    expect((annotation.children.last as Text).data, '漢字');
  });

  test('converts annotated kanji from its reading when romaji is enabled', () {
    final spans = japaneseDisplaySpans(
      '食べる 【た・べる】',
      style: null,
      showFurigana: false,
      showRomaji: true,
    );

    expect(_plainText(spans), 'taberu ');
  });

  test(
    'supports actual full-width bracket readings with middle-dot separators',
    () {
      final spans = japaneseDisplaySpans(
        '学校【がっ・こう】と友達 【とも・だち】',
        style: null,
        showFurigana: false,
        showRomaji: true,
      );

      expect(_plainText(spans), 'gakkoutotomodachi ');

      final rubySpans = japaneseDisplaySpans(
        '食べる 【た・べる】',
        style: null,
        showFurigana: true,
        showRomaji: false,
      );
      final ruby = rubySpans.first as WidgetSpan;
      final annotation = ruby.child as Column;
      expect((annotation.children.first as Text).data, 'たべる');
      expect((annotation.children.last as Text).data, '食べる');
    },
  );

  test(
    'supports actual alternative readings and removes markup when disabled',
    () {
      final spans = japaneseDisplaySpans(
        '家 【1) うち; 2) いえ】',
        style: null,
        showFurigana: false,
        showRomaji: true,
      );

      expect(_plainText(spans), 'uchi / ie ');
    },
  );

  test('transliterates Japanese embedded in Spanish and English text', () {
    final examples = <String, String>{
      'ES': 'La palabra 見る【み・る】 significa to see.',
      'EN': 'The word 見る【み・る】 means to see.',
    };

    for (final entry in examples.entries) {
      final spans = japaneseDisplaySpans(
        entry.value,
        style: null,
        showFurigana: false,
        showRomaji: true,
      );

      expect(_plainText(spans), contains('miru'), reason: entry.key);
      expect(
        _plainText(spans),
        contains(entry.key == 'ES' ? 'La palabra' : 'The word'),
      );
    }
  });

  test('preserves kanji that has no compatible explicit reading', () {
    final spans = japaneseDisplaySpans(
      '日本語を勉強します',
      style: null,
      showFurigana: false,
      showRomaji: true,
    );

    expect(_plainText(spans), "日本語o勉強shimasu");
  });

  for (final locale in [const Locale('es'), const Locale('en')]) {
    testWidgets('applies romaji preference in ${locale.languageCode}', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            furiganaEnabledProvider.overrideWith(_FuriganaDisabled.new),
            romajiEnabledProvider.overrideWith(_RomajiEnabled.new),
          ],
          child: MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: Column(
                children: [
                  Builder(
                    builder: (context) =>
                        Text(AppLocalizations.of(context)!.showRomaji),
                  ),
                  const JapaneseText('見る【み・る】'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('miru'), findsOneWidget);
      expect(
        find.text(
          locale.languageCode == 'es'
              ? 'Mostrar romaji para kana'
              : 'Show romaji for kana',
        ),
        findsOneWidget,
      );
    });
  }
}

class _RomajiEnabled extends RomajiNotifier {
  @override
  Future<bool> build() async => true;
}

class _FuriganaDisabled extends FuriganaNotifier {
  @override
  Future<bool> build() async => false;
}

String _plainText(List<InlineSpan> spans) => spans.map((span) {
  if (span is TextSpan) return span.text ?? '';
  if (span is WidgetSpan && span.child is Text) {
    return (span.child as Text).data ?? '';
  }
  return '';
}).join();
