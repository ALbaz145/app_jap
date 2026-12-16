// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tae Kim\'s Guide';

  @override
  String get lessons => 'Lessons';

  @override
  String get progress => 'Progress';

  @override
  String get settings => 'Settings';

  @override
  String get lesson => 'Lesson';

  @override
  String get back => 'Back';

  @override
  String get loadingLessons => 'Loading lessons…';

  @override
  String get loadingSection => 'Loading section…';

  @override
  String get loadingLesson => 'Loading lesson…';

  @override
  String get loadingProgress => 'Loading progress…';

  @override
  String unableToLoadGuide(Object error) {
    return 'Unable to load guide: $error';
  }

  @override
  String unableToLoadSection(Object error) {
    return 'Unable to load section: $error';
  }

  @override
  String unableToLoadLesson(Object error) {
    return 'Unable to load lesson: $error';
  }

  @override
  String unableToLoadLessonContent(Object error) {
    return 'Unable to load lesson content: $error';
  }

  @override
  String get unableToLoadProgress => 'Unable to load your progress.';

  @override
  String get lessonNotFound => 'Lesson not found.';

  @override
  String get noLessonsAvailable => 'No lessons available.';

  @override
  String get completed => 'Completed';

  @override
  String get lastOpened => 'Last opened';

  @override
  String get none => 'None';

  @override
  String get practice => 'Practice';

  @override
  String get lessonType => 'Lesson';

  @override
  String get markCompleted => 'Mark as completed';

  @override
  String get markIncomplete => 'Mark as incomplete';

  @override
  String get completedLessons => 'Completed lessons';

  @override
  String completedCount(Object completed, Object total) {
    return '$completed of $total';
  }

  @override
  String get completeLessonHint => 'Complete a lesson to see it listed here.';

  @override
  String get completedHeading => 'Completed';

  @override
  String get aboutGuide => 'About this guide';

  @override
  String get guideTitle => 'Tae Kim\'s Guide to Learning Japanese';

  @override
  String get authorAdapted =>
      'Written by Tae Kim. Content has been adapted and modified.';

  @override
  String get contentLicense => 'Content license';

  @override
  String get licenseDescription =>
      'Creative Commons Attribution-NonCommercial-ShareAlike 3.0 United States (CC BY-NC-SA 3.0 US). You may share and adapt this material with attribution, for non-commercial purposes, and distribute adaptations under the same license.';

  @override
  String get viewLicense => 'View CC BY-NC-SA 3.0 US license';

  @override
  String get verifyLicense =>
      'Verify the current license at the original guide before republishing. This app is non-commercial.';

  @override
  String get unableOpenLink => 'Unable to open the link.';

  @override
  String get themeAppearance => 'Appearance';

  @override
  String get loadingThemeSettings => 'Loading theme preference…';

  @override
  String get themeSettingsError => 'Unable to load the theme. Tap to retry.';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get readingDisplay => 'Text and Japanese reading';

  @override
  String get textSizeSmall => 'Small text';

  @override
  String get textSizeMedium => 'Medium text';

  @override
  String get textSizeLarge => 'Large text';

  @override
  String get showFurigana => 'Show furigana when available';

  @override
  String get showRomaji => 'Show romaji for kana';

  @override
  String get loadingPreferences => 'Loading preferences…';

  @override
  String get preferencesError =>
      'Unable to load this preference. Tap to retry.';
}
