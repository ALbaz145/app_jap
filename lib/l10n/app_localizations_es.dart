// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Guía de Tae Kim';

  @override
  String get lessons => 'Lecciones';

  @override
  String get progress => 'Progreso';

  @override
  String get settings => 'Ajustes';

  @override
  String get lesson => 'Lección';

  @override
  String get back => 'Atrás';

  @override
  String get loadingLessons => 'Cargando lecciones…';

  @override
  String get loadingSection => 'Cargando sección…';

  @override
  String get loadingLesson => 'Cargando lección…';

  @override
  String get loadingProgress => 'Cargando progreso…';

  @override
  String unableToLoadGuide(Object error) {
    return 'No se pudo cargar la guía: $error';
  }

  @override
  String unableToLoadSection(Object error) {
    return 'No se pudo cargar la sección: $error';
  }

  @override
  String unableToLoadLesson(Object error) {
    return 'No se pudo cargar la lección: $error';
  }

  @override
  String unableToLoadLessonContent(Object error) {
    return 'No se pudo cargar el contenido: $error';
  }

  @override
  String get unableToLoadProgress => 'No se pudo cargar tu progreso.';

  @override
  String get lessonNotFound => 'No se encontró la lección.';

  @override
  String get noLessonsAvailable => 'No hay lecciones disponibles.';

  @override
  String get completed => 'Completada';

  @override
  String get lastOpened => 'Última lección abierta';

  @override
  String get none => 'Ninguna';

  @override
  String get practice => 'Práctica';

  @override
  String get lessonType => 'Lección';

  @override
  String get markCompleted => 'Marcar como completada';

  @override
  String get markIncomplete => 'Marcar como no completada';

  @override
  String get completedLessons => 'Lecciones completadas';

  @override
  String completedCount(Object completed, Object total) {
    return '$completed de $total';
  }

  @override
  String get completeLessonHint => 'Completa una lección para verla aquí.';

  @override
  String get completedHeading => 'Completadas';

  @override
  String get aboutGuide => 'Acerca de esta guía';

  @override
  String get guideTitle => 'Guía de Tae Kim para aprender japonés';

  @override
  String get authorAdapted =>
      'Escrita por Tae Kim. El contenido se ha adaptado y modificado.';

  @override
  String get contentLicense => 'Licencia del contenido';

  @override
  String get licenseDescription =>
      'Creative Commons Atribución-NoComercial-CompartirIgual 3.0 Estados Unidos (CC BY-NC-SA 3.0 US). Puedes compartir y adaptar este material con atribución, para fines no comerciales y distribuyendo las adaptaciones bajo la misma licencia.';

  @override
  String get viewLicense => 'Ver licencia CC BY-NC-SA 3.0 US';

  @override
  String get verifyLicense =>
      'Verifica la licencia vigente en la guía original antes de volver a publicar. Esta aplicación no es comercial.';

  @override
  String get unableOpenLink => 'No se pudo abrir el enlace.';

  @override
  String get themeAppearance => 'Apariencia';

  @override
  String get loadingThemeSettings => 'Cargando preferencia de tema…';

  @override
  String get themeSettingsError =>
      'No se pudo cargar el tema. Toca para reintentar.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get readingDisplay => 'Texto y lectura japonesa';

  @override
  String get textSizeSmall => 'Texto pequeño';

  @override
  String get textSizeMedium => 'Texto mediano';

  @override
  String get textSizeLarge => 'Texto grande';

  @override
  String get showFurigana => 'Mostrar furigana cuando esté disponible';

  @override
  String get showRomaji => 'Mostrar romaji para kana';

  @override
  String get loadingPreferences => 'Cargando preferencias…';

  @override
  String get preferencesError =>
      'No se pudo cargar esta preferencia. Toca para reintentar.';
}
