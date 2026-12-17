# Content extraction procedure

Rebuilds `assets/content/` from the **Grammar Guide** of
[Tae Kim's Guide to Learning Japanese](https://guidetojapanese.org) (Creative
Commons Attribution-NonCommercial-ShareAlike, CC BY-NC-SA).

The scripts are kept in the repository so that every change made to the
original content (required by the license) stays reproducible and auditable.

## Steps

```sh
# 1. Download exactly one category and its lesson pages (sequential, spaced).
#    Category slugs: basic-grammar or essential. The latter maps to the site's
#    essential-grammar category path.
ALLOW_INSECURE_TLS=1 ./tools/content_extraction/fetch.sh \
  /tmp/tkj/lessons /tmp/tkj/listing essential

# 2. Convert each lesson's <div class="entry-content"> to clean Markdown.
python3 tools/content_extraction/convert.py /tmp/tkj/lessons /tmp/tkj/md

# 3. Generate assets. The verified Previous/Next chain for each category is
#    committed in build_assets.py; titles.json records official page titles.
cp tools/content_extraction/titles.json /tmp/tkj/titles.json
python3 tools/content_extraction/build_assets.py /tmp/tkj/md ./assets/content essential
```

`ALLOW_INSECURE_TLS=1` is an explicit opt-in for a known certificate-expiry
issue on the official source; TLS verification stays enabled by default. Omit
it when the source certificate validates normally. The builder updates only
the selected chapter and merges its chapter reference into the existing index.
`titles.json` holds official `<h1 class="entry-title">` titles fetched from
lesson HTML so generation remains reproducible offline.

## What the converter does

- Keeps only `<div class="entry-content">`; navigation ("Previous/Next post in
  series"), sidebars, footers, scripts and styles are dropped.
- Unwraps furigana tooltips (`span.popup`) and JS-hidden answers
  (`span.hide`/`span.toggle`): the app has no JavaScript, so answers are shown
  inline prefixed with `Answer:` and blank slots render as `＿`.
- Replaces `javascript:` controls ("Toggle answers") and turns YouTube iframes
  into plain links.
- Converts callout boxes (`div.sumbox`, `div.note`, `table.note`) to
  blockquotes, demotes headings one level and flattens layout/nested tables
  into Markdown pipe tables (honouring `colspan`, `rowspan` and in-cell `<br>`).
- Indents `<br>`-separated lines inside `<li>` so lists stay intact.

## Lesson order

`chapters/basic-grammar.json` follows the verified series chain `basic →
stateofbeing → … → adverbs`. `chapters/essential-grammar.json` follows the
separate verified chain `essential → polite → … → sentence_ending`; it contains
19 lessons and is listed second in `index.json`.

## Ground rules

- One chapter per run; do not bulk-crawl the site. Requests are sequential
  with a delay.
- Text only: images and KanjiVG are out of scope for now.
- After regenerating content, run `dart format .`, `flutter analyze` and
  `flutter test`.
