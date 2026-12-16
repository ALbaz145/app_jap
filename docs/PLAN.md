# Plan inicial del proyecto

## Estado del repositorio

- **Rama actual:** `fix/android-integration-test-dependency`.
- **Estado de Git:** cambios de integración Android y documentación pendientes del commit de esta tarea.
- Este plan registra el estado conocido; los estados «Pendiente» y «Por verificar» no implican aprobación de QA.

## Tareas

| Tarea | Agente | Estado | Siguiente paso |
|---|---|---|---|
| Preparar entorno Flutter | DevOps | SDK estable disponible | Flutter 3.50.3 / Dart 3.14.3 disponibles en `/home/chesco/flutter/bin` (no están en `PATH`); dependencias resueltas. |
| Flujo lista → lector → progreso | Frontend | Implementado; QA aprobado | `dart format` pasó; `flutter analyze` terminó con `No issues found`; `flutter test` pasó. |
| Persistencia con SharedPreferences | Backend | Implementado; QA aprobado | Las comprobaciones completas del proyecto pasaron; `flutter test` ejecutó 84 pruebas. |
| Ajustes mínimos | Frontend | **Completado; QA aprobado** | Tema (claro/oscuro/sistema), tamaño global de texto, furigana y romaji están persistidos localmente y aplicados en la app, incluyendo títulos japoneses y contenido del lector. Issue #4 corresponde a este alcance y permanece abierto; no se ha cerrado. QA aprobado: `dart format .` (50 archivos), `flutter analyze` (`No issues found`), `flutter test` (120 pruebas); cobertura: 84.97%. La integración Android se registra en JP-003. |
| Acerca de y licencia | Frontend | Implementado; verificación de vigencia pendiente | Verificar las condiciones vigentes antes de publicar. |
| Fuente Noto Sans JP | DevOps | Completada | Variable TTF `assets/fonts/NotoSansJP-VF.ttf` (9,590,732 bytes), declarada en Flutter y aplicada como fuente global. Licencia SIL Open Font License 1.1 en `assets/fonts/OFL.txt` (4,388 bytes). Orígenes oficiales: [fuente Noto CJK](https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/Variable/TTF/Subset/NotoSansJP-VF.ttf) y [licencia Google Fonts](https://raw.githubusercontent.com/google/fonts/main/ofl/notosansjp/OFL.txt). |
| QA | QA | **JP-002 y JP-003 aprobados; JP-004 pendiente de aprobación final** | Para JP-002: `dart format .`: 50 archivos; `flutter analyze`: `No issues found`; `flutter test`: 120 pruebas aprobadas; cobertura: 84.97%. Para JP-003: `flutter test` aprobó 126 pruebas y la integración Android fue aprobada en un Samsung SM N960U (ID `261531453c057ece`). |

## Próximos pasos recomendados

| ID | Tarea | Estado | Issue | Responsable | Criterio de aceptación |
|---|---|---|---|---|---|
| JP-001 | Activar Flutter/Dart en `PATH` y ejecutar `dart format .`, `flutter analyze` y `flutter test`. | **Completado** | https://github.com/ALbaz145/app_jap/issues/3 | DevOps / QA | PATH persistido; Flutter 3.50.3 / Dart 3.14.3. `dart format .`: 35 archivos, sin cambios; `flutter analyze`: `No issues found`; `flutter test`: 84 pruebas aprobadas. |
| JP-002 | Implementar ajustes de lectura: tema, tamaño global de texto, furigana y romaji, persistidos localmente. | **Completado; QA aprobado** | https://github.com/ALbaz145/app_jap/issues/4 — permanece abierto | Backend / Frontend / QA | Tema claro/oscuro/sistema, tamaño global de texto, furigana y romaji están persistidos con SharedPreferences y aplicados en la app; el texto japonés y los títulos reflejan las preferencias. Furigana reconoce `漢字《かな》` y `漢字【かな】`; romaji translitera kana y usa solo lecturas anotadas para kanji, conservando el kanji sin lectura anotada. QA aprobado: `dart format .` (50 archivos), `flutter analyze` (`No issues found`), `flutter test` (120 pruebas); cobertura: 84.97%. La integración Android se registra en JP-003. El issue #4 no se ha cerrado. |
| JP-003 | Añadir `integration_test` para el flujo principal y ejecutar las pruebas Android en un dispositivo físico. | **Completado; QA aprobado** | https://github.com/ALbaz145/app_jap/issues/5 — completado, no cerrado; issue #11 creada | QA / Frontend / Backend | `flutter test` aprobó 126 pruebas y la integración Android fue aprobada en un Samsung SM N960U (ID `261531453c057ece`). |
| JP-004 | Mejorar el renderizado Markdown para enlaces, tablas, bloques de código y desmarcado de lecciones completadas. | **Implementación completada; pendiente de QA final** | https://github.com/ALbaz145/app_jap/issues/6 — permanece abierto; issue #10 creada | Frontend / Backend / QA | Enlaces externos clicables, tablas con desplazamiento horizontal, bloques de código monoespaciados y desplazables, y acción de desmarcado en el lector conectada a `ProgressNotifier.markLessonIncomplete`. Se añadió una prueba de persistencia del desmarcado. Validación técnica: `dart format . --output=none` revisó 53 archivos sin cambios; `flutter analyze` sin problemas; `flutter test` aprobó 126 pruebas. La implementación está completa, pero JP-004 e issue #6 no se cerrarán hasta la aprobación final de QA. |
| JP-005 | Verificar las licencias del contenido y de la fuente antes de publicar. | Verificación documentada; pendiente de revisión final | [#7](https://github.com/ALbaz145/app_jap/issues/7) | QA / DevOps | Creative Commons Attribution-NonCommercial-ShareAlike (CC BY-NC-SA) y SIL OFL 1.1 documentadas; la verificación de la versión/jurisdicción aplicable sigue pendiente. Detalle y fuentes: [LICENSE_VERIFICATION.md](LICENSE_VERIFICATION.md). |
| JP-006 | Crear una rama nueva para el siguiente hito. | Pendiente | [#8](https://github.com/ALbaz145/app_jap/issues/8) | DevOps | La rama se crea desde `main` actualizado, con nombre acorde al tipo de cambio y sin trabajar directamente en `main`. |

Flutter/Dart quedó añadido de forma persistente al `PATH` del entorno. Verificado: Flutter 3.50.3 y Dart 3.14.3 desde `/home/chesco/flutter/bin`.

## Criterios de aceptación

- **Preparar entorno Flutter:** Flutter estable y dependencias resueltas; la app puede ejecutarse para Android; los comandos de comprobación se pueden lanzar desde la raíz del proyecto. Registrar versiones o errores relevantes.
- **Flujo lista → lector → progreso:** la lista presenta las lecciones disponibles; seleccionar una abre el lector con su contenido; el usuario puede marcar una lección como completada y navegar de vuelta sin perder el contexto. El estado se refleja en la lista.
- **Persistencia con SharedPreferences:** el progreso y las preferencias acordadas se guardan localmente y se restauran tras cerrar y volver a abrir la app. Manejar valores ausentes con valores predeterminados; no añadir base de datos.
- **Ajustes mínimos:** existe una pantalla accesible desde la navegación; contiene solo preferencias básicas acordadas, y cualquier preferencia persistible conserva su valor al reiniciar la app.
- **Acerca de/licencia:** la pantalla atribuye la guía a Tae Kim, enlaza a `https://guidetojapanese.org` y comunica la licencia aplicable, incluyendo el uso no comercial y compartir derivados bajo la misma licencia. Verificar la licencia vigente antes de publicar; no añadir anuncios de pago ni compras dentro de la app.
- **Noto Sans JP:** la fuente está incluida en `assets`, declarada en la configuración de Flutter y aplicada al texto japonés; verificar visualmente kana y kanji y respetar la licencia de la fuente.
- **QA:** `dart format .`, `flutter analyze` y `flutter test` finalizan sin errores; verificar la navegación principal y ejecutar `flutter build apk` cuando el entorno lo permita. QA debe aprobar antes de cerrar o fusionar la tarea.
