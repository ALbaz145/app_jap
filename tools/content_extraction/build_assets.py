#!/usr/bin/env python3
"""Generate assets/content/ (index.json, chapter json, lesson md, LICENSE)."""
import json
import sys
from pathlib import Path

# Usage: python3 build_assets.py [markdown_dir] [assets_content_dir]
ROOT = (
    Path(sys.argv[2])
    if len(sys.argv) > 2
    else Path(__file__).resolve().parents[1] / "assets" / "content"
)
MD = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/tmp/opencode/md")
_titles = MD.parent / "titles.json"
if not _titles.exists():
    _titles = Path(__file__).resolve().parent / "titles.json"
TITLES = json.loads(_titles.read_text(encoding="utf-8"))

CHAIN = [
    "basic",
    "stateofbeing",
    "stateofbeing_ex",
    "particlesintro",
    "particlesintro_ex",
    "adjectives",
    "adjectives_ex",
    "verbs",
    "verbs_ex",
    "negativeverbs",
    "negativeverbs_ex",
    "past_tense",
    "pasttense_ex",
    "verbparticles",
    "in-transitive",
    "clause",
    "nounparticles",
    "adverbs",
]

CHAPTER_ID = "basic-grammar"
CHAPTER_TITLE = "Basic Grammar"
CHAPTER_SOURCE = "https://guidetojapanese.org/learn/category/grammar-guide/basic-grammar/"
GUIDE_SOURCE = "https://guidetojapanese.org/learn/grammar"

LICENSE_NAME = "Creative Commons Attribution-NonCommercial-ShareAlike 3.0 US (CC BY-NC-SA 3.0 US)"
LICENSE_URL = "https://creativecommons.org/licenses/by-nc-sa/3.0/us/"


def lesson_type(slug: str) -> str:
    return "practice" if slug.endswith("_ex") else "lesson"


def build() -> None:
    (ROOT / "chapters").mkdir(parents=True, exist_ok=True)
    (ROOT / "lessons").mkdir(parents=True, exist_ok=True)

    lessons = []
    for idx, slug in enumerate(CHAIN, start=1):
        src = MD / f"{slug}.md"
        if not src.exists():
            raise SystemExit(f"missing markdown for {slug}")
        text = src.read_text(encoding="utf-8").rstrip("\n")
        footer = (
            "\n\n---\n\n*Adapted from "
            "[Tae Kim's Guide to Learning Japanese](https://guidetojapanese.org/learn/grammar) "
            "under [CC BY-NC-SA 3.0 US](https://creativecommons.org/licenses/by-nc-sa/3.0/us/). "
            "Changes made: formatting normalized, interactive controls removed.*"
        )
        (ROOT / "lessons" / f"{slug}.md").write_text(text + footer + "\n", encoding="utf-8")
        lessons.append(
            {
                "id": slug,
                "slug": slug,
                "title": TITLES[slug],
                "type": lesson_type(slug),
                "order": idx,
                "file": f"lessons/{slug}.md",
                "source": f"{GUIDE_SOURCE}/{slug}",
            }
        )

    chapter = {
        "id": CHAPTER_ID,
        "title": CHAPTER_TITLE,
        "order": 1,
        "source": CHAPTER_SOURCE,
        "lessons": lessons,
    }
    (ROOT / "chapters" / f"{CHAPTER_ID}.json").write_text(
        json.dumps(chapter, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )

    index = {
        "schemaVersion": 1,
        "title": "Tae Kim's Guide to Learning Japanese — Grammar Guide",
        "author": "Tae Kim",
        "license": {"name": LICENSE_NAME, "url": LICENSE_URL},
        "source": GUIDE_SOURCE,
        "notice": (
            "The content in this application has been adapted and modified from the "
            "original guide (HTML converted to Markdown, formatting normalized, "
            "navigation and interactive controls removed). It is distributed under "
            "CC BY-NC-SA 3.0 US. See assets/content/LICENSE.md."
        ),
        "chapters": [
            {"id": CHAPTER_ID, "title": CHAPTER_TITLE, "order": 1, "file": f"chapters/{CHAPTER_ID}.json"}
        ],
    }
    (ROOT / "index.json").write_text(
        json.dumps(index, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"lessons: {len(lessons)}")
    print("files:", sorted(p.name for p in ROOT.rglob("*") if p.is_file()))


if __name__ == "__main__":
    build()
