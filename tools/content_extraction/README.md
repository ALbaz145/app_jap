# Content extraction procedure

Rebuilds `assets/content/` from the **Grammar Guide** of
[Tae Kim's Guide to Learning Japanese](https://guidetojapanese.org) (Creative
Commons Attribution-NonCommercial-ShareAlike, CC BY-NC-SA).

The scripts are kept in the repository so that every change made to the
original content (required by the license) stays reproducible and auditable.

## Steps

```sh
# 1. Download the category listing and the lesson pages (sequential, spaced).
./fetch.sh /tmp/tkj/lessons /tmp/tkj/listing

# 2. Convert each lesson's <div class="entry-content"> to clean Markdown.
python3 convert.py /tmp/tkj/lessons /tmp/tkj/md

# 3. Regenerate index.json, chapters/*.json and the lesson files.
#    titles.json holds the official <h1 class="entry-title"> of each page
#    (fetched from the lesson HTML; it is committed so this step is
#    reproducible without re-downloading anything).
python3 build_assets.py /tmp/tkj/md ./assets/content
```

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

The order of `chapters/basic-grammar.json` follows the category listing and
was cross-checked against the "Previous/Next post in series" navigation of
every lesson page: `basic → stateofbeing → … → adverbs`. The next series entry
(`essential`) belongs to another chapter and is intentionally excluded.

## Ground rules

- One chapter per run ("Basic Grammar", 18 lessons). Do not bulk-crawl the
  site; requests are sequential with a delay.
- Text only: images and KanjiVG are out of scope for now.
- After regenerating content, run `dart format .`, `flutter analyze` and
  `flutter test`.
