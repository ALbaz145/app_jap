import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'package:app_jap/data/models/chapter.dart';
import 'package:app_jap/data/models/content_index.dart';
import 'package:app_jap/data/models/lesson_search_result.dart';
import 'package:app_jap/data/models/app_text_size.dart';
import 'package:app_jap/data/models/app_theme_mode.dart';
import 'package:app_jap/data/models/progress.dart';
import 'package:app_jap/data/providers/content_providers.dart';
import 'package:app_jap/data/providers/progress_providers.dart';
import 'package:app_jap/data/providers/settings_providers.dart';
import 'package:app_jap/data/repositories/content_repository.dart';
import 'package:app_jap/data/repositories/progress_repository.dart';
import 'package:app_jap/data/repositories/settings_repository.dart';
import 'package:app_jap/main.dart' as app;

import 'data/fakes/content_fixtures.dart';

void main() {
  testWidgets('lists lessons and opens the Markdown reader', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    expect(find.text('Fixture Chapter'), findsOneWidget);
    expect(find.text('First Lesson'), findsOneWidget);

    await tester.tap(find.text('First Lesson'));
    await tester.pumpAndSettle();

    expect(find.text('First Lesson'), findsNWidgets(2));
    expect(find.textContaining('particles'), findsOneWidget);
    expect(find.textContaining('ボブは学生。'), findsOneWidget);
  });

  testWidgets('reader saves last opened and completed progress', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryProgressRepository();
    await tester.pumpWidget(_testApp(progress: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('First Lesson'));
    await tester.pumpAndSettle();
    expect(repository.progress.lastOpenedLessonId, 'first');

    await tester.tap(find.text('Mark as completed'));
    await tester.pumpAndSettle();
    expect(repository.progress.isLessonCompleted('first'), isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('reader lets the user mark and unmark a completed lesson', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryProgressRepository();
    await tester.pumpWidget(_testApp(progress: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('First Lesson'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as completed'));
    await tester.pumpAndSettle();
    expect(repository.progress.isLessonCompleted('first'), isTrue);

    await tester.tap(find.text('Mark as incomplete'));
    await tester.pumpAndSettle();
    expect(repository.progress.isLessonCompleted('first'), isFalse);
    expect(find.text('Mark as completed'), findsOneWidget);
  });

  testWidgets('settings shows attribution and opens the generic CC license', (
    WidgetTester tester,
  ) async {
    final previousPlatform = UrlLauncherPlatform.instance;
    final launcher = _TestUrlLauncherPlatform();
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previousPlatform);

    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(find.text('About this guide'), findsOneWidget);
    expect(
      find.text('Written by Tae Kim. Content has been adapted and modified.'),
      findsOneWidget,
    );
    expect(find.text('View CC BY-NC-SA license'), findsOneWidget);
    expect(find.textContaining('NonCommercial'), findsOneWidget);

    await tester.tap(find.text('View CC BY-NC-SA license'));
    await tester.pumpAndSettle();
    expect(
      launcher.launchedUrl,
      'https://creativecommons.org/licenses/by-nc-sa/',
    );
  });

  testWidgets('navigates between the three bottom destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Completed lessons'), findsOneWidget);
    expect(find.text('Last opened'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('About this guide'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(find.text('First Lesson'), findsOneWidget);
  });
}

Widget _testApp({_MemoryProgressRepository? progress}) => ProviderScope(
  overrides: [
    contentRepositoryProvider.overrideWithValue(_FixtureContentRepository()),
    progressRepositoryProvider.overrideWithValue(
      progress ?? _MemoryProgressRepository(),
    ),
    settingsRepositoryProvider.overrideWithValue(_TestSettingsRepository()),
  ],
  child: const app.MainApp(),
);

class _TestSettingsRepository implements SettingsRepository {
  @override
  Future<AppThemeMode> loadThemeMode() async => AppThemeMode.system;

  @override
  Future<AppTextSize> loadTextSize() async => AppTextSize.medium;

  @override
  Future<bool> loadFuriganaEnabled() async => false;

  @override
  Future<bool> loadRomajiEnabled() async => false;

  @override
  Future<void> saveThemeMode(AppThemeMode themeMode) async {}

  @override
  Future<void> saveTextSize(AppTextSize textSize) async {}

  @override
  Future<void> saveFuriganaEnabled(bool enabled) async {}

  @override
  Future<void> saveRomajiEnabled(bool enabled) async {}
}

class _FixtureContentRepository implements ContentRepository {
  final ContentIndex _index = ContentIndex.fromJson(
    jsonDecode(fixtureIndexJson) as Map<String, dynamic>,
  );
  final Chapter _chapter = Chapter.fromJson(
    jsonDecode(fixtureChapterJson) as Map<String, dynamic>,
  );

  @override
  Future<ContentIndex> loadIndex() async => _index;

  @override
  Future<Chapter> loadChapter(String chapterId) async => _chapter;

  @override
  Future<List<Lesson>> loadLessons() async => _chapter.lessons;

  @override
  Future<String> loadLessonContent(String lessonId) async => switch (lessonId) {
    'first' => fixtureFirstLessonBody,
    'second' => fixtureSecondLessonBody,
    'first_ex' => fixturePracticeBody,
    _ => throw StateError('Unknown test lesson: $lessonId'),
  };

  @override
  Future<List<LessonSearchResult>> search(String query) async => const [];
}

class _MemoryProgressRepository implements ProgressRepository {
  Progress progress = Progress.empty;

  @override
  Future<Progress> loadProgress() async => progress;

  @override
  Future<void> saveProgress(Progress progress) async {
    this.progress = progress;
  }
}

class _TestUrlLauncherPlatform extends UrlLauncherPlatform {
  String? launchedUrl;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launch(
    String url, {
    required bool useSafariVC,
    required bool useWebView,
    required bool enableJavaScript,
    required bool enableDomStorage,
    required bool universalLinksOnly,
    required Map<String, String> headers,
    String? webOnlyWindowName,
  }) async {
    launchedUrl = url;
    return true;
  }
}
