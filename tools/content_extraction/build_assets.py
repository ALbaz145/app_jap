#!/usr/bin/env python3
"""Generate chapter metadata and attributed Markdown assets for one category."""
import json
import sys
from pathlib import Path

# Usage: python3 build_assets.py [markdown_dir] [assets_content_dir]
#                                  [category_slug] [ordered_slugs_file]
ROOT = (
    Path(sys.argv[2])
    if len(sys.argv) > 2
    else Path(__file__).resolve().parents[1] / "assets" / "content"
)
MD = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/tmp/opencode/md")
CATEGORY_SLUG = sys.argv[3] if len(sys.argv) > 3 else "basic-grammar"
ORDERED_SLUGS = Path(sys.argv[4]) if len(sys.argv) > 4 else None
_titles = MD.parent / "titles.json"
if not _titles.exists():
    _titles = Path(__file__).resolve().parent / "titles.json"
TITLES = json.loads(_titles.read_text(encoding="utf-8"))

CATEGORIES = {
    "basic-grammar": {
        "id": "basic-grammar",
        "title": "Basic Grammar",
        "order": 1,
        "source": "https://guidetojapanese.org/learn/category/grammar-guide/basic-grammar/",
        "chain": [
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
        ],
    },
    "essential": {
        "id": "essential-grammar",
        "title": "Essential Grammar",
        "order": 2,
        "source": "https://guidetojapanese.org/learn/category/grammar-guide/essential-grammar/",
        "chain": [
            "essential",
            "polite",
            "people",
            "question",
            "compound",
            "teform",
            "potential",
            "surunaru",
            "conditionals",
            "must",
            "desire",
            "actionclause",
            "define",
            "try",
            "favors",
            "requests",
            "numbers",
            "slang",
            "sentence_ending",
        ],
    },
}
GUIDE_SOURCE = "https://guidetojapanese.org/learn/grammar"
LICENSE_NAME = "Creative Commons Attribution-NonCommercial-ShareAlike (CC BY-NC-SA)"
LICENSE_URL = "https://creativecommons.org/share-your-work/cclicenses/"


def lesson_type(slug: str) -> str:
    return "practice" if slug.endswith("_ex") else "lesson"


def lesson_chain(category: dict) -> list[str]:
    if ORDERED_SLUGS is not None:
        return [
            line.strip()
            for line in ORDERED_SLUGS.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]
    if category["chain"] is not None:
        return category["chain"]
    raise SystemExit(f"an ordered slugs file is required for category {CATEGORY_SLUG}")


def build() -> None:
    if CATEGORY_SLUG not in CATEGORIES:
        raise SystemExit(f"unsupported category: {CATEGORY_SLUG}")
    category = CATEGORIES[CATEGORY_SLUG]
    ROOT.joinpath("chapters").mkdir(parents=True, exist_ok=True)
    ROOT.joinpath("lessons").mkdir(parents=True, exist_ok=True)

    lessons = []
    for idx, slug in enumerate(lesson_chain(category), start=1):
        src = MD / f"{slug}.md"
        if not src.exists():
            raise SystemExit(f"missing markdown for {slug}")
        if slug not in TITLES:
            raise SystemExit(f"missing official title for {slug} in {_titles}")
        text = src.read_text(encoding="utf-8").rstrip("\n")
        footer = (
            "\n\n---\n\n*Adapted from "
            f"[Tae Kim's Guide to Learning Japanese]({GUIDE_SOURCE}/{slug}) "
            "under [CC BY-NC-SA](https://creativecommons.org/share-your-work/cclicenses/). "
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
        "id": category["id"],
        "title": category["title"],
        "order": category["order"],
        "source": category["source"],
        "lessons": lessons,
    }
    (ROOT / "chapters" / f"{category['id']}.json").write_text(
        json.dumps(chapter, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )

    index_path = ROOT / "index.json"
    if index_path.exists():
        index = json.loads(index_path.read_text(encoding="utf-8"))
    else:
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
                "CC BY-NC-SA. See assets/content/LICENSE.md."
            ),
            "chapters": [],
        }
    chapter_ref = {
        "id": category["id"],
        "title": category["title"],
        "order": category["order"],
        "file": f"chapters/{category['id']}.json",
    }
    chapters = [item for item in index["chapters"] if item["id"] != category["id"]]
    chapters.append(chapter_ref)
    index["chapters"] = sorted(chapters, key=lambda item: item["order"])
    index_path.write_text(json.dumps(index, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"category: {category['title']}")
    print(f"lessons: {len(lessons)}")
    print("files:", sorted(p.name for p in ROOT.rglob("*") if p.is_file()))


if __name__ == "__main__":
    build()
