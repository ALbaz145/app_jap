/// Minimal content fixtures used by the repository and provider tests.
library;

const fixtureIndexJson = '''
{
  "schemaVersion": 1,
  "title": "Fixture Guide",
  "author": "Fixture Author",
  "license": {
    "name": "CC BY-NC-SA 3.0 US",
    "url": "https://creativecommons.org/licenses/by-nc-sa/3.0/us/"
  },
  "source": "https://example.org/grammar",
  "notice": "Adapted and modified content.",
  "chapters": [
    {
      "id": "fixture-chapter",
      "title": "Fixture Chapter",
      "order": 1,
      "file": "chapters/fixture-chapter.json"
    }
  ]
}
''';

const fixtureChapterJson = '''
{
  "id": "fixture-chapter",
  "title": "Fixture Chapter",
  "order": 1,
  "source": "https://example.org/category/fixture",
  "lessons": [
    {
      "id": "second",
      "slug": "second",
      "title": "Second Lesson",
      "type": "lesson",
      "order": 2,
      "file": "lessons/second.md",
      "source": "https://example.org/grammar/second"
    },
    {
      "id": "first",
      "slug": "first",
      "title": "First Lesson",
      "type": "lesson",
      "order": 1,
      "file": "lessons/first.md",
      "source": "https://example.org/grammar/first"
    },
    {
      "id": "first_ex",
      "slug": "first_ex",
      "title": "First Practice Exercises",
      "type": "practice",
      "order": 3,
      "file": "lessons/first_ex.md",
      "source": "https://example.org/grammar/first_ex"
    }
  ]
}
''';

const fixtureFirstLessonBody = '''
# First Lesson

The particles **は** and **が** introduce topics.

## Examples

  1. ボブは学生。
     Bob is a student.
''';

const fixtureSecondLessonBody = '''
# Second Lesson

Verbs describe actions and states of being.
''';

const fixturePracticeBody = '''
# First Practice Exercises

Fill in each blank with the correct particle.
''';

/// Asset map rooted at `assets/content/`.
Map<String, String> fixtureAssets() => {
  'assets/content/index.json': fixtureIndexJson,
  'assets/content/chapters/fixture-chapter.json': fixtureChapterJson,
  'assets/content/lessons/first.md': fixtureFirstLessonBody,
  'assets/content/lessons/second.md': fixtureSecondLessonBody,
  'assets/content/lessons/first_ex.md': fixturePracticeBody,
};
