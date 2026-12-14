import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_jap/data/models/content_exception.dart';
import 'package:app_jap/data/providers/content_providers.dart';
import 'package:app_jap/data/repositories/asset_content_repository.dart';

import '../fakes/content_fixtures.dart';
import '../fakes/failing_content_repository.dart';
import '../fakes/fake_asset_bundle.dart';

void main() {
  ProviderContainer buildContainer({AssetContentRepository? repository}) {
    final container = ProviderContainer(
      overrides: [
        contentRepositoryProvider.overrideWithValue(
          repository ??
              AssetContentRepository(bundle: FakeAssetBundle(fixtureAssets())),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test(
    'contentRepositoryProvider exposes the packaged repository by default',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        container.read(contentRepositoryProvider),
        isA<AssetContentRepository>(),
      );
    },
  );

  test('contentIndexProvider resolves the packaged index', () async {
    final container = buildContainer();

    expect(container.read(contentIndexProvider), isA<AsyncLoading>());
    final index = await container.read(contentIndexProvider.future);

    expect(index.title, 'Fixture Guide');
    expect(index.chapters.single.id, 'fixture-chapter');
    expect(container.read(contentIndexProvider).hasValue, isTrue);
  });

  test(
    'contentIndexProvider surfaces ContentException as AsyncError',
    () async {
      final container = buildContainer(
        repository: AssetContentRepository(bundle: FakeAssetBundle(const {})),
      );

      await expectLater(
        container.read(contentIndexProvider.future),
        throwsA(
          isA<ContentException>().having(
            (e) => e.kind,
            'kind',
            ContentErrorKind.assetNotFound,
          ),
        ),
      );
      final state = container.read(contentIndexProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<ContentException>());
    },
  );

  test('chapterProvider resolves a single chapter', () async {
    final container = buildContainer();

    final chapter = await container.read(
      chapterProvider('fixture-chapter').future,
    );

    expect(chapter.id, 'fixture-chapter');
    expect(chapter.lessons, hasLength(3));
  });

  test('chapterProvider rejects unknown ids', () async {
    final container = buildContainer();

    await expectLater(
      container.read(chapterProvider('missing').future),
      throwsA(
        isA<ContentException>().having(
          (e) => e.kind,
          'kind',
          ContentErrorKind.chapterNotFound,
        ),
      ),
    );
  });

  test('lessonsProvider flattens the chapter lessons', () async {
    final container = buildContainer();

    final lessons = await container.read(lessonsProvider.future);

    expect(lessons.map((lesson) => lesson.id), ['first', 'second', 'first_ex']);
  });

  test('lessonContentProvider resolves markdown bodies', () async {
    final container = buildContainer();

    final body = await container.read(lessonContentProvider('first').future);

    expect(body, startsWith('# First Lesson'));
  });

  test('lessonContentProvider rejects unknown lesson ids', () async {
    final container = buildContainer();

    await expectLater(
      container.read(lessonContentProvider('missing').future),
      throwsA(
        isA<ContentException>().having(
          (e) => e.kind,
          'kind',
          ContentErrorKind.lessonNotFound,
        ),
      ),
    );
  });

  test('lessonSearchProvider returns matching lessons', () async {
    final container = buildContainer();

    final results = await container.read(
      lessonSearchProvider('particles').future,
    );

    expect(results.single.lesson.id, 'first');
    expect(results.single.snippet, contains('particles'));
  });

  test('lessonSearchProvider returns no hits for a blank query', () async {
    final container = buildContainer();

    expect(await container.read(lessonSearchProvider('  ').future), isEmpty);
  });

  test('every content provider reports repository failures', () async {
    final container = ProviderContainer(
      overrides: [
        contentRepositoryProvider.overrideWithValue(
          const FailingContentRepository(ContentErrorKind.chapterNotFound),
        ),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(lessonsProvider.future),
      throwsA(
        isA<ContentException>().having(
          (e) => e.kind,
          'kind',
          ContentErrorKind.chapterNotFound,
        ),
      ),
    );
    await expectLater(
      container.read(chapterProvider('any').future),
      throwsA(isA<ContentException>()),
    );
  });
}
