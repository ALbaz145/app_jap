import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Guía de Tae Kim'**
  String get appTitle;

  /// No description provided for @lessons.
  ///
  /// In es, this message translates to:
  /// **'Lecciones'**
  String get lessons;

  /// No description provided for @progress.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get progress;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @lesson.
  ///
  /// In es, this message translates to:
  /// **'Lección'**
  String get lesson;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get back;

  /// No description provided for @loadingLessons.
  ///
  /// In es, this message translates to:
  /// **'Cargando lecciones…'**
  String get loadingLessons;

  /// No description provided for @loadingSection.
  ///
  /// In es, this message translates to:
  /// **'Cargando sección…'**
  String get loadingSection;

  /// No description provided for @loadingLesson.
  ///
  /// In es, this message translates to:
  /// **'Cargando lección…'**
  String get loadingLesson;

  /// No description provided for @loadingProgress.
  ///
  /// In es, this message translates to:
  /// **'Cargando progreso…'**
  String get loadingProgress;

  /// No description provided for @unableToLoadGuide.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la guía: {error}'**
  String unableToLoadGuide(Object error);

  /// No description provided for @unableToLoadSection.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la sección: {error}'**
  String unableToLoadSection(Object error);

  /// No description provided for @unableToLoadLesson.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la lección: {error}'**
  String unableToLoadLesson(Object error);

  /// No description provided for @unableToLoadLessonContent.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el contenido: {error}'**
  String unableToLoadLessonContent(Object error);

  /// No description provided for @unableToLoadProgress.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar tu progreso.'**
  String get unableToLoadProgress;

  /// No description provided for @lessonNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró la lección.'**
  String get lessonNotFound;

  /// No description provided for @noLessonsAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay lecciones disponibles.'**
  String get noLessonsAvailable;

  /// No description provided for @completed.
  ///
  /// In es, this message translates to:
  /// **'Completada'**
  String get completed;

  /// No description provided for @lastOpened.
  ///
  /// In es, this message translates to:
  /// **'Última lección abierta'**
  String get lastOpened;

  /// No description provided for @none.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get none;

  /// No description provided for @practice.
  ///
  /// In es, this message translates to:
  /// **'Práctica'**
  String get practice;

  /// No description provided for @lessonType.
  ///
  /// In es, this message translates to:
  /// **'Lección'**
  String get lessonType;

  /// No description provided for @markCompleted.
  ///
  /// In es, this message translates to:
  /// **'Marcar como completada'**
  String get markCompleted;

  /// No description provided for @markIncomplete.
  ///
  /// In es, this message translates to:
  /// **'Marcar como no completada'**
  String get markIncomplete;

  /// No description provided for @completedLessons.
  ///
  /// In es, this message translates to:
  /// **'Lecciones completadas'**
  String get completedLessons;

  /// No description provided for @completedCount.
  ///
  /// In es, this message translates to:
  /// **'{completed} de {total}'**
  String completedCount(Object completed, Object total);

  /// No description provided for @completeLessonHint.
  ///
  /// In es, this message translates to:
  /// **'Completa una lección para verla aquí.'**
  String get completeLessonHint;

  /// No description provided for @completedHeading.
  ///
  /// In es, this message translates to:
  /// **'Completadas'**
  String get completedHeading;

  /// No description provided for @aboutGuide.
  ///
  /// In es, this message translates to:
  /// **'Acerca de esta guía'**
  String get aboutGuide;

  /// No description provided for @guideTitle.
  ///
  /// In es, this message translates to:
  /// **'Guía de Tae Kim para aprender japonés'**
  String get guideTitle;

  /// No description provided for @authorAdapted.
  ///
  /// In es, this message translates to:
  /// **'Escrita por Tae Kim. El contenido se ha adaptado y modificado.'**
  String get authorAdapted;

  /// No description provided for @contentLicense.
  ///
  /// In es, this message translates to:
  /// **'Licencia del contenido'**
  String get contentLicense;

  /// No description provided for @licenseDescription.
  ///
  /// In es, this message translates to:
  /// **'Creative Commons Atribución-NoComercial-CompartirIgual 3.0 Estados Unidos (CC BY-NC-SA 3.0 US). Puedes compartir y adaptar este material con atribución, para fines no comerciales y distribuyendo las adaptaciones bajo la misma licencia.'**
  String get licenseDescription;

  /// No description provided for @viewLicense.
  ///
  /// In es, this message translates to:
  /// **'Ver licencia CC BY-NC-SA 3.0 US'**
  String get viewLicense;

  /// No description provided for @verifyLicense.
  ///
  /// In es, this message translates to:
  /// **'Verifica la licencia vigente en la guía original antes de volver a publicar. Esta aplicación no es comercial.'**
  String get verifyLicense;

  /// No description provided for @unableOpenLink.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el enlace.'**
  String get unableOpenLink;

  /// No description provided for @themeAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get themeAppearance;

  /// No description provided for @loadingThemeSettings.
  ///
  /// In es, this message translates to:
  /// **'Cargando preferencia de tema…'**
  String get loadingThemeSettings;

  /// No description provided for @themeSettingsError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el tema. Toca para reintentar.'**
  String get themeSettingsError;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @readingDisplay.
  ///
  /// In es, this message translates to:
  /// **'Texto y lectura japonesa'**
  String get readingDisplay;

  /// No description provided for @textSizeSmall.
  ///
  /// In es, this message translates to:
  /// **'Texto pequeño'**
  String get textSizeSmall;

  /// No description provided for @textSizeMedium.
  ///
  /// In es, this message translates to:
  /// **'Texto mediano'**
  String get textSizeMedium;

  /// No description provided for @textSizeLarge.
  ///
  /// In es, this message translates to:
  /// **'Texto grande'**
  String get textSizeLarge;

  /// No description provided for @showFurigana.
  ///
  /// In es, this message translates to:
  /// **'Mostrar furigana cuando esté disponible'**
  String get showFurigana;

  /// No description provided for @showRomaji.
  ///
  /// In es, this message translates to:
  /// **'Mostrar romaji para kana'**
  String get showRomaji;

  /// No description provided for @loadingPreferences.
  ///
  /// In es, this message translates to:
  /// **'Cargando preferencias…'**
  String get loadingPreferences;

  /// No description provided for @preferencesError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar esta preferencia. Toca para reintentar.'**
  String get preferencesError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
