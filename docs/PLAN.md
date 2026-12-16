# Plan inicial del proyecto

## Estado del repositorio

- **Última actualización:** 16 de diciembre de 2026; issues #5 y #11 cerrados tras validar la integración Android en Samsung SM N960U y confirmar la dependencia `integration_test` en `main`.
- La documentación y las validaciones registradas aquí no sustituyen una aprobación de QA; los estados «Pendiente» y «Por verificar» no implican aprobación.

## Tareas

| Tarea | Agente | Estado | Siguiente paso |
|---|---|---|---|
| Preparar entorno Flutter | DevOps | SDK estable disponible | Flutter 3.50.3 / Dart 3.14.3 disponibles en `/home/chesco/flutter/bin` (no están en `PATH`); dependencias resueltas. |
| Flujo lista → lector → progreso | Frontend | Implementado; QA aprobado | `dart format` pasó; `flutter analyze` terminó con `No issues found`; `flutter test` pasó. |
| Persistencia con SharedPreferences | Backend | Implementado; QA aprobado | Las comprobaciones completas del proyecto pasaron; `flutter test` ejecutó 84 pruebas. |
| Ajustes mínimos | Frontend | **Completado; QA aprobado** | Tema (claro/oscuro/sistema), tamaño global de texto, furigana y romaji están persistidos localmente y aplicados en la app, incluyendo títulos japoneses y contenido del lector. Issue #4 corresponde a este alcance y permanece abierto; no se ha cerrado. QA aprobado: `dart format .` (50 archivos), `flutter analyze` (`No issues found`), `flutter test` (120 pruebas); cobertura: 84.97%. La integración Android se registra en JP-003. |
| Acerca de y licencia | Frontend | Implementado; documentación de licencias mergeada; revisión final pendiente | PR #13 mergeado; confirmar la licencia vigente y completar la revisión final antes de publicar. |
| Fuente Noto Sans JP | DevOps | Completada | Variable TTF `assets/fonts/NotoSansJP-VF.ttf` (9,590,732 bytes), declarada en Flutter y aplicada como fuente global. Licencia SIL Open Font License 1.1 en `assets/fonts/OFL.txt` (4,388 bytes). Orígenes oficiales: [fuente Noto CJK](https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/Variable/TTF/Subset/NotoSansJP-VF.ttf) y [licencia Google Fonts](https://raw.githubusercontent.com/google/fonts/main/ofl/notosansjp/OFL.txt). |
| QA | QA | **JP-002, JP-003 y JP-004 aprobados** | Para JP-002: `dart format .`: 50 archivos; `flutter analyze`: `No issues found`; `flutter test`: 120 pruebas aprobadas; cobertura: 84.97%. Para JP-003: `flutter test` aprobó 126 pruebas y la integración Android fue aprobada en un Samsung SM N960U (ID `261531453c057ece`). Para JP-004: QA aprobó 126 pruebas; cobertura: 85.70%. |

## Próximos pasos recomendados

| ID | Tarea | Estado | Issue | Responsable | Criterio de aceptación |
|---|---|---|---|---|---|
| JP-001 | Activar Flutter/Dart en `PATH` y ejecutar `dart format .`, `flutter analyze` y `flutter test`. | **Completado** | https://github.com/ALbaz145/app_jap/issues/3 | DevOps / QA | PATH persistido; Flutter 3.50.3 / Dart 3.14.3. `dart format .`: 35 archivos, sin cambios; `flutter analyze`: `No issues found`; `flutter test`: 84 pruebas aprobadas. |
| JP-002 | Implementar ajustes de lectura: tema, tamaño global de texto, furigana y romaji, persistidos localmente. | **Completado; QA aprobado** | https://github.com/ALbaz145/app_jap/issues/4 — permanece abierto | Backend / Frontend / QA | Tema claro/oscuro/sistema, tamaño global de texto, furigana y romaji están persistidos con SharedPreferences y aplicados en la app; el texto japonés y los títulos reflejan las preferencias. Furigana reconoce `漢字《かな》` y `漢字【かな】`; romaji translitera kana y usa solo lecturas anotadas para kanji, conservando el kanji sin lectura anotada. QA aprobado: `dart format .` (50 archivos), `flutter analyze` (`No issues found`), `flutter test` (120 pruebas); cobertura: 84.97%. La integración Android se registra en JP-003. El issue #4 no se ha cerrado. |
| JP-003 | Añadir `integration_test` para el flujo principal y ejecutar las pruebas Android en un dispositivo físico. | **Completado; QA aprobado; issues #5 y #11 cerrados** | [#5](https://github.com/ALbaz145/app_jap/issues/5) · [#11](https://github.com/ALbaz145/app_jap/issues/11) · [PR #12](https://github.com/ALbaz145/app_jap/pull/12) — merge `079297e9e5d341cc5c63adda6d58eaecb10f1eed` | QA / Frontend / Backend | `integration_test: sdk: flutter` está declarado en `pubspec.yaml`; se añadió en `4551481f507c01821724a242884a87819bbdee8c` y está incluido en `main` mediante el merge `c00c54dc63fb93f5c1c2d1425b094048a5c1a330`. PR #12 reporta 126 pruebas aprobadas y la integración Android aprobada en Samsung SM N960U (ID `261531453c057ece`); su check CI `test` pasó. |
| JP-004 | Mejorar el renderizado Markdown para enlaces, tablas, bloques de código y desmarcado de lecciones completadas. | **COMPLETADO; QA aprobado** | [Issue #6](https://github.com/ALbaz145/app_jap/issues/6) — cerrado tras QA; [PR #12](https://github.com/ALbaz145/app_jap/pull/12); commit `4551481` | Frontend / Backend / QA | Enlaces externos clicables, tablas con desplazamiento horizontal, bloques de código monoespaciados y desplazables, y acción de desmarcado en el lector conectada a `ProgressNotifier.markLessonIncomplete`. Se añadió una prueba de persistencia del desmarcado. QA aprobó `flutter test` (126 pruebas) con cobertura de 85.70%. |
| JP-005 | Verificar las licencias del contenido y de la fuente antes de publicar. | **COMPLETADO; verificación documental aprobada; issue #7 cerrado** | [#7](https://github.com/ALbaz145/app_jap/issues/7) — cerrado tras la aprobación de QA · [PR #13](https://github.com/ALbaz145/app_jap/pull/13) | QA / DevOps | QA aprobó la verificación documental: contenido Tae Kim bajo la denominación genérica CC BY-NC-SA (sin versión/jurisdicción atribuida) y Noto Sans JP bajo SIL OFL 1.1; `flutter test` aprobó 126 pruebas, `flutter analyze` no encontró problemas y cobertura: 85.70%. La aprobación jurídica final antes de publicar queda fuera del alcance de QA y sigue pendiente. Detalle y fuentes: [LICENSE_VERIFICATION.md](LICENSE_VERIFICATION.md).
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
