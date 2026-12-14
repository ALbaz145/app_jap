import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/settings_providers.dart';

final _rubyPattern = RegExp(
  r'((?:お|ご)?[一-龯々〆ヵヶ]+[ぁ-ゖァ-ヺー]*)(\s*)[《【]([^》】]+)[》】]',
);
final _kanaRunPattern = RegExp(r'[ぁ-ゖァ-ヺー]+');
final _numberedReadingPattern = RegExp(r'\d+\)\s*');

/// Builds display spans for plain Japanese text and explicit ruby notation.
///
/// The bundled guide uses both `漢字《かな》` and `漢字【かな】`. Its readings
/// may use `・` as a visual syllable separator and, occasionally, list numbered
/// alternative readings. Those separators are removed for romaji conversion.
/// Kanji without an adjacent, parseable reading are deliberately preserved:
/// guessing a kanji reading would be misleading, so only its kana is converted.
List<InlineSpan> japaneseDisplaySpans(
  String source, {
  required TextStyle? style,
  required bool showFurigana,
  required bool showRomaji,
}) {
  final spans = <InlineSpan>[];
  var cursor = 0;
  for (final match in _rubyPattern.allMatches(source)) {
    if (match.start > cursor) {
      spans.add(
        TextSpan(
          text: _displayKana(source.substring(cursor, match.start), showRomaji),
          style: style,
        ),
      );
    }

    final word = match.group(1)!;
    final spacing = match.group(2)!;
    final readings = _readingsFor(match.group(3)!);
    if (readings == null || !_containsKanji(word)) {
      spans.add(
        TextSpan(
          text: _displayKana(
            source.substring(match.start, match.end),
            showRomaji,
          ),
          style: style,
        ),
      );
    } else if (showFurigana) {
      final readingText = readings.join(' / ');
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                showRomaji ? kanaToRomaji(readingText) : readingText,
                style: style?.copyWith(fontSize: (style.fontSize ?? 16) * 0.55),
              ),
              Text(word, style: style),
            ],
          ),
        ),
      );
      if (spacing.isNotEmpty) spans.add(TextSpan(text: spacing, style: style));
    } else {
      spans.add(
        TextSpan(
          text: showRomaji ? readings.map(kanaToRomaji).join(' / ') : word,
          style: style,
        ),
      );
      if (spacing.isNotEmpty) spans.add(TextSpan(text: spacing, style: style));
    }
    cursor = match.end;
  }
  if (cursor < source.length) {
    spans.add(
      TextSpan(
        text: _displayKana(source.substring(cursor), showRomaji),
        style: style,
      ),
    );
  }
  return spans;
}

/// Text widget for Japanese-bearing labels outside the lesson Markdown reader.
/// It uses the same persisted display preferences as the reader.
class JapaneseText extends ConsumerWidget {
  const JapaneseText(
    this.data, {
    this.style,
    this.maxLines,
    this.overflow,
    this.selectable = false,
    super.key,
  });

  final String data;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool selectable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showFurigana = ref.watch(furiganaEnabledProvider).value ?? false;
    final showRomaji = ref.watch(romajiEnabledProvider).value ?? false;
    final resolvedStyle = (style ?? DefaultTextStyle.of(context).style)
        .copyWith(height: 1.5);
    final span = TextSpan(
      style: resolvedStyle,
      children: japaneseDisplaySpans(
        data,
        style: resolvedStyle,
        showFurigana: showFurigana,
        showRomaji: showRomaji,
      ),
    );
    if (selectable) {
      return SelectableText.rich(
        span,
        maxLines: maxLines,
        semanticsLabel: data,
      );
    }
    return Text.rich(span, maxLines: maxLines, overflow: overflow);
  }
}

String _displayKana(String value, bool showRomaji) =>
    showRomaji ? kanaToRomaji(value) : value;

bool _containsKanji(String value) => RegExp(r'[一-龯々〆]').hasMatch(value);

/// Returns valid kana reading alternatives after removing the guide's middle
/// dots. Numbered alternatives such as `1) うち; 2) いえ` are supported too.
List<String>? _readingsFor(String source) {
  final alternatives = source.contains('／') || source.contains('/')
      ? source.split(RegExp(r'[／/]'))
      : _numberedReadingPattern.hasMatch(source)
      ? source.split(RegExp(r'\s*;\s*|\s*；\s*'))
      : [source];
  final readings = <String>[];
  for (final alternative in alternatives) {
    final withoutNumber = alternative.replaceAll(_numberedReadingPattern, '');
    final reading = withoutNumber.replaceAll('・', '').trim();
    if (reading.isEmpty || !_isKanaOnly(reading)) return null;
    readings.add(reading);
  }
  return readings.isEmpty ? null : readings;
}

bool _isKanaOnly(String value) {
  final stripped = value.replaceAll(_kanaRunPattern, '');
  return stripped.isEmpty;
}

/// Converts hiragana and katakana to Hepburn-style romaji without changing
/// kanji, Latin text, punctuation, or whitespace. Kanji readings are only
/// supplied by [japaneseDisplaySpans] when the content explicitly annotates
/// them; this function never guesses readings.
String kanaToRomaji(String input) {
  final kana = input.runes.map(_normalizeKatakana).toList(growable: false);
  final result = StringBuffer();
  var lastVowel = '';
  for (var index = 0; index < kana.length; index++) {
    final current = String.fromCharCode(kana[index]);
    if (current == 'っ') {
      if (index + 1 < kana.length) {
        final next = _kanaSyllable(kana, index + 1);
        if (next.isNotEmpty && next[0] != 'n') result.write(next[0]);
      }
      continue;
    }
    if (current == 'ー') {
      if (lastVowel.isNotEmpty) result.write(lastVowel);
      continue;
    }
    if (current == 'ん') {
      final next = index + 1 < kana.length
          ? _kanaSyllable(kana, index + 1)
          : '';
      result.write(RegExp(r'^[aeiouy]').hasMatch(next) ? "n'" : 'n');
      lastVowel = '';
      continue;
    }

    final isDigraph = _hasDigraphAt(kana, index);
    final syllable = _kanaSyllable(kana, index);
    if (syllable.isEmpty) {
      result.write(current);
      lastVowel = '';
      continue;
    }
    result.write(syllable);
    lastVowel = _vowelOf(syllable);
    if (isDigraph) index++;
  }
  return result.toString();
}

int _normalizeKatakana(int rune) =>
    rune >= 0x30a1 && rune <= 0x30f6 ? rune - 0x60 : rune;

String _kanaSyllable(List<int> kana, int index) {
  if (index >= kana.length) return '';
  final current = String.fromCharCode(kana[index]);
  if (index + 1 < kana.length) {
    final next = String.fromCharCode(kana[index + 1]);
    final digraph = _digraphs['$current$next'];
    if (digraph != null) return digraph;
  }
  return _syllables[current] ?? '';
}

bool _hasDigraphAt(List<int> kana, int index) {
  if (index + 1 >= kana.length) return false;
  final current = String.fromCharCode(kana[index]);
  final next = String.fromCharCode(kana[index + 1]);
  return _digraphs.containsKey('$current$next');
}

String _vowelOf(String syllable) {
  for (final char in syllable.runes.toList().reversed) {
    if ('aeiou'.contains(String.fromCharCode(char))) {
      return String.fromCharCode(char);
    }
  }
  return '';
}

const _syllables = <String, String>{
  'あ': 'a',
  'い': 'i',
  'う': 'u',
  'え': 'e',
  'お': 'o',
  'か': 'ka',
  'き': 'ki',
  'く': 'ku',
  'け': 'ke',
  'こ': 'ko',
  'さ': 'sa',
  'し': 'shi',
  'す': 'su',
  'せ': 'se',
  'そ': 'so',
  'た': 'ta',
  'ち': 'chi',
  'つ': 'tsu',
  'て': 'te',
  'と': 'to',
  'な': 'na',
  'に': 'ni',
  'ぬ': 'nu',
  'ね': 'ne',
  'の': 'no',
  'は': 'ha',
  'ひ': 'hi',
  'ふ': 'fu',
  'へ': 'he',
  'ほ': 'ho',
  'ま': 'ma',
  'み': 'mi',
  'む': 'mu',
  'め': 'me',
  'も': 'mo',
  'や': 'ya',
  'ゆ': 'yu',
  'よ': 'yo',
  'ら': 'ra',
  'り': 'ri',
  'る': 'ru',
  'れ': 're',
  'ろ': 'ro',
  'わ': 'wa',
  'ゐ': 'wi',
  'ゑ': 'we',
  'を': 'o',
  'ゔ': 'vu',
  'が': 'ga',
  'ぎ': 'gi',
  'ぐ': 'gu',
  'げ': 'ge',
  'ご': 'go',
  'ざ': 'za',
  'じ': 'ji',
  'ず': 'zu',
  'ぜ': 'ze',
  'ぞ': 'zo',
  'だ': 'da',
  'ぢ': 'ji',
  'づ': 'zu',
  'で': 'de',
  'ど': 'do',
  'ば': 'ba',
  'び': 'bi',
  'ぶ': 'bu',
  'べ': 'be',
  'ぼ': 'bo',
  'ぱ': 'pa',
  'ぴ': 'pi',
  'ぷ': 'pu',
  'ぺ': 'pe',
  'ぽ': 'po',
  'ぁ': 'a',
  'ぃ': 'i',
  'ぅ': 'u',
  'ぇ': 'e',
  'ぉ': 'o',
  'ゃ': 'ya',
  'ゅ': 'yu',
  'ょ': 'yo',
  'ゎ': 'wa',
  'ゕ': 'ka',
  'ゖ': 'ke',
};

const _digraphs = <String, String>{
  'きゃ': 'kya',
  'きゅ': 'kyu',
  'きょ': 'kyo',
  'しゃ': 'sha',
  'しゅ': 'shu',
  'しょ': 'sho',
  'ちゃ': 'cha',
  'ちゅ': 'chu',
  'ちょ': 'cho',
  'にゃ': 'nya',
  'にゅ': 'nyu',
  'にょ': 'nyo',
  'ひゃ': 'hya',
  'ひゅ': 'hyu',
  'ひょ': 'hyo',
  'みゃ': 'mya',
  'みゅ': 'myu',
  'みょ': 'myo',
  'りゃ': 'rya',
  'りゅ': 'ryu',
  'りょ': 'ryo',
  'ぎゃ': 'gya',
  'ぎゅ': 'gyu',
  'ぎょ': 'gyo',
  'じゃ': 'ja',
  'じゅ': 'ju',
  'じょ': 'jo',
  'びゃ': 'bya',
  'びゅ': 'byu',
  'びょ': 'byo',
  'ぴゃ': 'pya',
  'ぴゅ': 'pyu',
  'ぴょ': 'pyo',
  'うぃ': 'wi',
  'うぇ': 'we',
  'うぉ': 'wo',
  'きぇ': 'kye',
  'ぎぇ': 'gye',
  'しぇ': 'she',
  'じぇ': 'je',
  'ちぇ': 'che',
  'にぇ': 'nye',
  'ひぇ': 'hye',
  'びぇ': 'bye',
  'ぴぇ': 'pye',
  'てぃ': 'ti',
  'でぃ': 'di',
  'とぅ': 'tu',
  'どぅ': 'du',
  'ふぁ': 'fa',
  'ふぃ': 'fi',
  'ふぇ': 'fe',
  'ふぉ': 'fo',
  'ふゅ': 'fyu',
  'ゔぁ': 'va',
  'ゔぃ': 'vi',
  'ゔぇ': 've',
  'ゔぉ': 'vo',
  'ゔゅ': 'vyu',
};
