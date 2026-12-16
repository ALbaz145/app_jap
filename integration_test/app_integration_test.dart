import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_jap/data/repositories/shared_preferences_progress_repository.dart';
import 'package:app_jap/data/repositories/shared_preferences_settings_repository.dart';
import 'package:app_jap/l10n/app_localizations.dart';
import 'package:app_jap/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'starts, navigates, completes a real lesson, and restores the theme',
    (tester) async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.clear();

      await tester.pumpWidget(const ProviderScope(child: app.MainApp()));
      await tester.pumpAndSettle();

      final navigation = find.byType(NavigationBar);
      var localizations = AppLocalizations.of(tester.element(navigation))!;
      expect(find.text(localizations.lessons), findsWidgets);
      final chapterOverview = find.text('Chapter Overview', findRichText: true);
      expect(chapterOverview, findsOneWidget);

      // Visit Progress and Settings before opening an actual bundled lesson.
      await tester.tap(
        find.descendant(
          of: navigation,
          matching: find.text(localizations.progress),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(localizations.completedLessons), findsOneWidget);
      expect(find.text(localizations.lastOpened), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(localizations.settings),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text(localizations.themeAppearance), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(localizations.lessons),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chapter Overview', findRichText: true));
      await tester.pumpAndSettle();

      expect(find.text('Basic Grammatical Structures'), findsOneWidget);
      expect(
        find.textContaining('basic grammatical structure'),
        findsOneWidget,
      );

      final completionLabel = find.text(localizations.markCompleted);
      await tester.ensureVisible(completionLabel);
      await tester.tap(completionLabel);
      await tester.pumpAndSettle();

      final savedProgress = jsonDecode(
        preferences.getString(SharedPreferencesProgressRepository.storageKey)!,
      ) as Map<String, dynamic>;
      expect(savedProgress['completedLessonIds'], contains('basic'));
      expect(savedProgress['lastOpenedLessonId'], 'basic');
      await tester.tap(find.byTooltip(localizations.back));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(localizations.progress),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(localizations.completedHeading), findsOneWidget);
      expect(
        find.text('Chapter Overview', findRichText: true),
        findsNWidgets(2),
      );

      // Choose dark mode, which must survive disposal and recreation of the
      // widget/provider tree just as it does when the app is opened again.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(localizations.settings),
        ),
      );
      await tester.pumpAndSettle();
      final darkMode = find.text(localizations.themeDark);
      await tester.ensureVisible(darkMode);
      await tester.tap(darkMode);
      await tester.pumpAndSettle();

      expect(
        preferences.getString(SharedPreferencesSettingsRepository.storageKey),
        'dark',
      );
      expect(
        Theme.of(tester.element(find.byType(NavigationBar))).brightness,
        Brightness.dark,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const ProviderScope(child: app.MainApp()));
      await tester.pumpAndSettle();

      localizations = AppLocalizations.of(
        tester.element(find.byType(NavigationBar)),
      )!;
      expect(
        Theme.of(tester.element(find.byType(NavigationBar))).brightness,
        Brightness.dark,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(localizations.settings),
        ),
      );
      await tester.pumpAndSettle();
      expect(preferences.getString('app_theme_mode'), 'dark');
      expect(find.text(localizations.themeDark), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(localizations.lessons),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chapter Overview', findRichText: true));
      await tester.pumpAndSettle();
      final reopenedCompletion = find.ancestor(
        of: find.text(localizations.markIncomplete),
        matching: find.byType(CheckboxListTile),
      );
      await tester.ensureVisible(find.text(localizations.markIncomplete));
      expect(tester.widget<CheckboxListTile>(reopenedCompletion).value, isTrue);
    },
  );
}
