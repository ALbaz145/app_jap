#!/usr/bin/env bash
# Fetch the "Basic Grammar" category listing and every lesson page as HTML.
#
# The requests are sequential and spaced out on purpose: the goal is a
# reasonable one-off extraction of a chapter, not a bulk crawl.
#
# Usage: ./fetch.sh [output_html_dir] [listing_dir]
set -euo pipefail

BASE="https://guidetojapanese.org"
CATEGORY="$BASE/learn/category/grammar-guide/basic-grammar/"
OUT="${1:-/tmp/opencode/lessons}"
LIST="${2:-/tmp/opencode/listing}"
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36"
DELAY=2

mkdir -p "$OUT" "$LIST"
: > "$LIST/slugs.txt"

fetch() {
  local url="$1" dest="$2" code=""
  for attempt in 1 2 3 4 5; do
    code=$(curl -sL --max-time 60 -A "$UA" -o "$dest" -w "%{http_code}" "$url" || true)
    if [ "$code" = "200" ]; then return 0; fi
    sleep $((attempt * 5))
  done
  echo "FAILED ($code): $url" >&2
  return 1
}

# 1. Category listing pages (the listing is paginated).
page=1
while :; do
  url="$CATEGORY"
  [ "$page" -gt 1 ] && url="${CATEGORY}page/${page}/"
  dest="$LIST/category-${page}.html"
  fetch "$url" "$dest"
  # Lesson links in listing order.
  grep -ohE '<h2 class="entry-title"><a href="[^"]*/learn/grammar/[^"]+"' "$dest" \
    | sed -E 's|.*grammar/([^"]+)"|\1|' >> "$LIST/slugs.txt"
  if ! grep -q "page/$((page + 1))/" "$dest"; then break; fi
  page=$((page + 1))
  sleep "$DELAY"
done

# 2. One request per lesson.
while read -r slug; do
  [ -z "$slug" ] && continue
  fetch "$BASE/learn/grammar/$slug" "$OUT/${slug}.html"
  sleep "$DELAY"
done < "$LIST/slugs.txt"

echo "fetched $(find "$OUT" -name '*.html' | wc -l) lesson pages into $OUT"
