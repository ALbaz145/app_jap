#!/usr/bin/env python3
"""Convert extracted guidetojapanese.org lesson HTML into clean Markdown.

Pipeline (per lesson):
  1. Extract only the <div class="entry-content"> body (no nav/sidebar/footer).
  2. Drop series navigation, scripts, styles and svg icons.
  3. Replace YouTube iframes with plain links (no embedded media).
  4. Unwrap furigana tooltip spans and JS-hidden answer spans (the app has no JS).
  5. Turn whitespace-only answer blanks into a visible "＿".
  6. Turn callout boxes (div.note / div.sumbox / table.note) into blockquotes.
  7. Demote headings one level (content starts at <h2>).
  8. Flatten nested/layout tables, then convert every table to a Markdown
     pipe table honouring colspan/rowspan and in-cell <br>.
  9. Run html2text for the remaining HTML -> Markdown.
"""
import html
import re
import sys
from pathlib import Path

import html2text

# Usage: python3 convert.py [source_html_dir] [output_markdown_dir]
SRC = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/tmp/opencode/lessons")
OUT = Path(sys.argv[2]) if len(sys.argv) > 2 else Path("/tmp/opencode/md")
OUT.mkdir(parents=True, exist_ok=True)

TABLE_RE = re.compile(r"<table\b[^>]*>.*?</table>", re.IGNORECASE | re.DOTALL)


def find_elements(seg: str, tag: str = "table"):
    """Return (start, end) spans of top-level <tag> elements in seg."""
    pat = re.compile(rf"<{tag}\b[^>]*>|</{tag}>", re.IGNORECASE)
    spans = []
    depth = 0
    start = None
    for m in pat.finditer(seg):
        if m.group().startswith("</"):
            depth -= 1
            if depth == 0 and start is not None:
                spans.append((start, m.end()))
                start = None
        else:
            if depth == 0:
                start = m.start()
            depth += 1
    return spans


def extract_entry_content(html_text: str) -> str:
    marker = '<div class="entry-content"'
    i = html_text.index(marker)
    depth = 0
    for m in re.finditer(r"<div\b|</div>", html_text[i:]):
        if m.group() == "</div>":
            depth -= 1
            if depth == 0:
                return html_text[i : i + m.end()]
        else:
            depth += 1
    raise ValueError("unbalanced entry-content div")


def remove_balanced_div(seg: str, predicate) -> str:
    """Remove every <div ...> whose attrs match predicate together with its pair."""
    while True:
        tags = [(m.start(), m.end(), m.group()) for m in re.finditer(r"<div\b[^>]*>|</div>", seg)]
        target = None
        for idx, (_s, _e, tag) in enumerate(tags):
            if tag.startswith("</"):
                continue
            if predicate(tag):
                target = idx
                break
        if target is None:
            return seg
        depth = 0
        for j in range(target, len(tags)):
            if tags[j][2].startswith("</"):
                depth -= 1
            else:
                depth += 1
            if depth == 0:
                seg = seg[: tags[target][0]] + seg[tags[j][1] :]
                break
        else:
            return seg


def div_to_blockquote(seg: str, class_pattern: str) -> str:
    """Replace matching <div class=...> ... </div> with a blockquote."""
    tag_re = re.compile(r"<div\b[^>]*>|</div>")
    while True:
        tags = [(m.start(), m.end(), m.group()) for m in tag_re.finditer(seg)]
        target = None
        for idx, (_s, _e, tag) in enumerate(tags):
            if tag.startswith("</"):
                continue
            if re.search(class_pattern, tag):
                target = idx
                break
        if target is None:
            return seg
        depth = 0
        for j in range(target, len(tags)):
            if tags[j][2].startswith("</"):
                depth -= 1
            else:
                depth += 1
            if depth == 0:
                seg = (
                    seg[: tags[target][0]]
                    + "<blockquote>"
                    + seg[tags[target][1] : tags[j][0]]
                    + "</blockquote>"
                    + seg[tags[j][1] :]
                )
                break
        else:
            return seg


def table_to_blockquote(seg: str) -> str:
    """Convert note-style tables (single message box) into blockquotes."""
    while True:
        span = None
        for s, e in find_elements(seg, "table"):
            open_tag = seg[s : seg.index(">", s) + 1]
            if re.search(r'class="[^"]*\bnote\b', open_tag):
                span = (s, e)
                break
        if span is None:
            return seg
        s, e = span
        inner = re.sub(r"^<table\b[^>]*>", "", seg[s:e], flags=re.IGNORECASE)
        inner = re.sub(r"</table>$", "", inner, flags=re.IGNORECASE)
        inner = re.sub(r"<caption[^>]*>(.*?)</caption>", r"<strong>\1</strong>", inner, flags=re.DOTALL)
        inner = re.sub(r"</?(tbody|tr|td|th)\b[^>]*>", "", inner, flags=re.IGNORECASE)
        seg = seg[:s] + "<blockquote>" + inner.strip() + "</blockquote>" + seg[e:]


def explode_nested_tables(seg: str) -> str:
    """Replace layout wrappers (tables containing tables) by their inner tables."""
    while True:
        replaced = False
        for s, e in find_elements(seg, "table"):
            inner = seg[s:e]
            body = inner[inner.index(">") + 1 : inner.rindex("</table>")]
            if "<table" in body.lower():
                nested = find_elements(body, "table")
                fragments = [body[ns:ne] for ns, ne in nested]
                # keep any non-table text of the wrapper (usually empty cells)
                stripped = re.sub(r"<table\b[^>]*>.*?</table>", " ", body, flags=re.IGNORECASE | re.DOTALL)
                stripped = re.sub(r"<[^>]+>", " ", stripped)
                stripped = html.unescape(stripped).strip()
                if stripped:
                    fragments.insert(0, stripped)
                seg = seg[:s] + "\n\n" + "\n\n".join(fragments) + "\n\n" + seg[e:]
                replaced = True
                break
        if not replaced:
            return seg


def cell_to_text(inner: str) -> str:
    """Convert a table cell's inner HTML into a single-line Markdown fragment."""
    inner = re.sub(r"<br\s*/?>", " / ", inner, flags=re.IGNORECASE)
    h = html2text.HTML2Text()
    h.body_width = 0
    h.ignore_images = True
    h.unicode_snob = True
    h.ignore_links = True
    text = h.handle(inner)
    text = html.unescape(text).replace("\xa0", " ")
    text = text.strip(" \t\r\n")
    text = re.sub(r"[ \t]*\n[ \t]*", " / ", text)
    text = re.sub(r" {2,}", " ", text)
    return text.strip(" /")


def caption_to_text(inner: str) -> str:
    h = html2text.HTML2Text()
    h.body_width = 0
    h.ignore_images = True
    h.unicode_snob = True
    text = h.handle(inner)
    return re.sub(r"\s+", " ", html.unescape(text)).strip()


def parse_table(table_html: str):
    open_tag = table_html[: table_html.index(">") + 1]
    inner = table_html[table_html.index(">") + 1 : -len("</table>")]
    caption = None
    m = re.search(r"<caption[^>]*>(.*?)</caption>", inner, re.DOTALL | re.IGNORECASE)
    if m:
        caption = caption_to_text(m.group(1))
        inner = inner[: m.start()] + inner[m.end() :]
    rows = re.findall(r"<tr[^>]*>(.*?)</tr>", inner, re.DOTALL | re.IGNORECASE)
    grid_rows = []
    occupied = {}
    ncols = 0
    has_th = False
    for r, row in enumerate(rows):
        cells = re.findall(r"<t([dh])([^>]*)>(.*?)</t\1>", row, re.DOTALL | re.IGNORECASE)
        c = 0
        for tag, attrs, content in cells:
            if tag == "h":
                has_th = True
            while (r, c) in occupied:
                c += 1
            cm = re.search(r'colspan="(\d+)"', attrs)
            colspan = int(cm.group(1)) if cm else 1
            rm = re.search(r'rowspan="(\d+)"', attrs)
            rowspan = int(rm.group(1)) if rm else 1
            hidden = re.search(r'class="[^"]*\bhide\b', attrs) is not None
            text = cell_to_text(content)
            if hidden and text:
                text = "Answer: " + text
            for dr in range(rowspan):
                for dc in range(colspan):
                    occupied[(r + dr, c + dc)] = text
            c += colspan
            ncols = max(ncols, c)
        grid_rows.append(r)
    nrows = max(occupied.keys(), default=(0, 0))[0] + 1
    grid = [[occupied.get((r, c), "") for c in range(ncols)] for r in range(nrows)]
    # drop rows that are entirely empty (layout spacer rows in the source)
    grid = [row for row in grid if any(cell.strip() for cell in row)]
    return open_tag, caption, grid, has_th


def table_to_markdown(table_html: str) -> str:
    _open, caption, grid, has_th = table_to_grid(table_html)
    if not grid or not grid[0]:
        return f"**{caption}**" if caption else ""
    out = []
    if caption:
        out.append(f"**{caption}**")
        out.append("")
    if has_th:
        header, body = grid[0], grid[1:]
    else:
        # Markdown requires a header row: keep every source row as data
        header, body = [""] * len(grid[0]), grid
    out.append("| " + " | ".join(_esc(c) for c in header) + " |")
    out.append("|" + "|".join("---" for _ in header) + "|")
    for row in body:
        row = row + [""] * (len(header) - len(row))
        out.append("| " + " | ".join(_esc(c) for c in row) + " |")
    return "\n" + "\n".join(out) + "\n"


# alias used above (kept separate for clarity)
table_to_grid = parse_table


def _esc(text: str) -> str:
    return text.replace("|", "\\|")


def convert_tables(seg: str):
    """Replace HTML tables by placeholder tokens; return (seg, markdown list)."""
    spans = find_elements(seg, "table")
    if not spans:
        return seg, []
    md_tables = []
    for idx, (s, e) in enumerate(spans):
        md_tables.append(table_to_markdown(seg[s:e]))
    # insert tokens from the last one backwards so offsets stay valid
    for idx, (s, e) in reversed(list(enumerate(spans))):
        seg = seg[:s] + f"\n\n%%TABLE_{idx}%%\n\n" + seg[e:]
    return seg, md_tables


def preprocess(seg: str) -> str:
    # series previous/next navigation
    seg = remove_balanced_div(seg, lambda t: "ppseries-nav-landmark" in t)
    seg = re.sub(r"<script\b.*?</script>", "", seg, flags=re.IGNORECASE | re.DOTALL)
    seg = re.sub(r"<style\b.*?</style>", "", seg, flags=re.IGNORECASE | re.DOTALL)
    seg = re.sub(r"<svg\b.*?</svg>", "", seg, flags=re.IGNORECASE | re.DOTALL)

    def iframe_sub(m: "re.Match[str]") -> str:
        src = re.search(r'src="([^"]+)"', m.group(0))
        if not src:
            return ""
        url = src.group(1)
        if url.startswith("//"):
            url = "https:" + url
        m2 = re.search(r"youtube\.com/embed/([\w-]+)", url)
        if m2:
            return f'<a href="https://www.youtube.com/watch?v={m2.group(1)}">Watch video</a>'
        return f'<a href="{url}">Video</a>'

    seg = re.sub(r"<iframe\b[^>]*>.*?</iframe>", iframe_sub, seg, flags=re.IGNORECASE | re.DOTALL)
    # JS-only controls (e.g. "Toggle answers") are useless in the app
    seg = re.sub(
        r'<a\b[^>]*href="javascript:[^"]*"[^>]*>.*?</a>',
        "",
        seg,
        flags=re.IGNORECASE | re.DOTALL,
    )
    # boxes that only held a JS control become empty: drop them
    seg = re.sub(r'<div\b[^>]*>\s*</div>', "", seg, flags=re.IGNORECASE)

    # furigana tooltips -> plain text
    seg = re.sub(
        r'<span[^>]*class="[^"]*popup[^"]*"[^>]*>(.*?)</span>',
        r"\1",
        seg,
        flags=re.IGNORECASE | re.DOTALL,
    )
    # JS-hidden answer spans -> plain text (answers stay visible in the app)
    seg = re.sub(
        r'<span[^>]*class="[^"]*\b(hide|toggle)\b[^"]*"[^>]*>(.*?)</span>',
        r"\2",
        seg,
        flags=re.IGNORECASE | re.DOTALL,
    )
    # blank answer slots -> visible placeholder
    seg = re.sub(
        r'<span[^>]*class="[^"]*answerline[^"]*"[^>]*>\s*</span>',
        "＿",
        seg,
        flags=re.IGNORECASE,
    )

    # callouts -> blockquotes
    seg = table_to_blockquote(seg)
    seg = div_to_blockquote(seg, r"\b(sumbox|note)\b")
    seg = re.sub(r'<span class="summary">(.*?)</span>', r"<strong>\1</strong>", seg, flags=re.DOTALL)

    # collapse duplicated emphasis tags (<strong><b>..</b></strong>)
    seg = re.sub(r"<strong>\s*<b>", "<strong>", seg, flags=re.IGNORECASE)
    seg = re.sub(r"</b>\s*</strong>", "</strong>", seg, flags=re.IGNORECASE)
    seg = re.sub(r"<b>\s*<strong>", "<strong>", seg, flags=re.IGNORECASE)
    seg = re.sub(r"</strong>\s*</b>", "</strong>", seg, flags=re.IGNORECASE)

    # headings demoted one level (content starts at <h2>)
    seg = re.sub(r"<h2\b", "<h1", seg, flags=re.IGNORECASE)
    seg = re.sub(r"</h2>", "</h1>", seg, flags=re.IGNORECASE)
    seg = re.sub(r"<h3\b", "<h2", seg, flags=re.IGNORECASE)
    seg = re.sub(r"</h3>", "</h2>", seg, flags=re.IGNORECASE)

    seg = explode_nested_tables(seg)
    seg, md_tables = convert_tables(seg)
    return seg, md_tables


def fix_list_continuations(md: str) -> str:
    """Indent lines that continue a list item (from <br> inside <li>).

    html2text emits such continuations at column 0, which would end the list.
    Only lines directly following a list item (no blank line in between) are
    re-indented to align with the item's content column.
    """
    lines = md.split("\n")
    out = []
    indent = None
    for line in lines:
        if line.strip() == "":
            indent = None
            out.append(line)
            continue
        if line.lstrip().startswith((">", "#", "|")):
            # blockquote / heading / table lines are left untouched
            if line.lstrip().startswith("|"):
                indent = None
            out.append(line)
            continue
        m = re.match(r"^(\s*)(\d+\.|[-*+])(\s+)", line)
        if m:
            indent = len(m.group(1)) + len(m.group(2)) + len(m.group(3))
            out.append(line)
            continue
        if indent is not None:
            out.append(" " * indent + line)
        else:
            out.append(line)
    return "\n".join(out)


def clean_blockquotes(md: str) -> str:
    """Drop empty blockquotes and trailing blank quote lines left by html2text."""
    lines = md.split("\n")
    out = []
    i = 0
    while i < len(lines):
        if lines[i].startswith(">"):
            j = i
            while j < len(lines) and lines[j].startswith(">"):
                j += 1
            block = list(lines[i:j])
            while block and block[-1].strip() == ">":
                block.pop()
            while block and block[0].strip() == ">":
                block.pop(0)
            if any(line.strip() not in (">", "") for line in block):
                out.extend(block)
                if j < len(lines) and lines[j].strip() != "":
                    out.append("")
            i = j
        else:
            out.append(lines[i])
            i += 1
    return "\n".join(out)


def to_markdown(seg: str, md_tables) -> str:
    h = html2text.HTML2Text()
    h.body_width = 0
    h.ignore_images = True
    h.ignore_emphasis = False
    h.unicode_snob = True
    h.inline_links = True
    md = h.handle(seg)
    md = html.unescape(md)
    md = md.replace("\xa0", " ")
    for idx, table_md in enumerate(md_tables):
        md = md.replace(f"%%TABLE_{idx}%%", "\n\n" + table_md.strip() + "\n\n")
    md = fix_list_continuations(md)
    md = clean_blockquotes(md)
    md = re.sub(r"[ \t]+\n", "\n", md)
    md = re.sub(r"\n{3,}", "\n\n", md)
    md = md.strip() + "\n"
    return md


def main() -> int:
    files = sorted(SRC.glob("*.html"))
    for f in files:
        raw = f.read_text(encoding="utf-8")
        seg = extract_entry_content(raw)
        seg, tables = preprocess(seg)
        md = to_markdown(seg, tables)
        (OUT / (f.stem + ".md")).write_text(md, encoding="utf-8")
        print(f"{f.stem}: {len(md)} chars")
    return 0


if __name__ == "__main__":
    sys.exit(main())
