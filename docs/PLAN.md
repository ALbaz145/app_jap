# Plan inicial del proyecto

## Estado del repositorio

- **Rama actual:** `feat/lesson-reader-progress` (creada desde el estado local actual).
- **Estado de Git:** se conservaron los cambios locales preexistentes; no se descartó ni limpió ningún archivo. Los cambios siguen sin commit.
- Este plan registra el estado conocido; los estados «Pendiente» y «Por verificar» no implican aprobación de QA.

## Tareas

| Tarea | Agente | Estado | Siguiente paso |
|---|---|---|---|
| Preparar entorno Flutter | DevOps | SDK estable disponible | Flutter 3.50.3 / Dart 3.14.3 disponibles en `/home/chesco/flutter/bin` (no están en `PATH`); dependencias resueltas. |
| Flujo lista → lector → progreso | Frontend | Implementado; QA aprobado | `dart format` pasó; `flutter analyze` terminó con `No issues found`; `flutter test` pasó. |
| Persistencia con SharedPreferences | Backend | Implementado; QA aprobado | Las comprobaciones completas del proyecto pasaron; `flutter test` ejecutó 84 pruebas. |
| Ajustes mínimos | Frontend | Parcial (atribución/licencia; UI localizada ES/EN) | Completar preferencias de tema, tamaño de texto, furigana y romaji en otra tarea. |
| Acerca de y licencia | Frontend | Implementado; verificación de vigencia pendiente | Verificar las condiciones vigentes antes de publicar. |
| Fuente Noto Sans JP | DevOps | Completada | Variable TTF `assets/fonts/NotoSansJP-VF.ttf` (9,590,732 bytes), declarada en Flutter y aplicada como fuente global. Licencia SIL Open Font License 1.1 en `assets/fonts/OFL.txt` (4,388 bytes). Orígenes oficiales: [fuente Noto CJK](https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/Variable/TTF/Subset/NotoSansJP-VF.ttf) y [licencia Google Fonts](https://raw.githubusercontent.com/google/fonts/main/ofl/notosansjp/OFL.txt). |
| QA | QA | **Aprobado** | `dart format` pasó; `flutter analyze` reportó `No issues found`; `flutter test` pasó con 84 pruebas. Las pruebas de integración no se ejecutaron por falta de emulador y de la carpeta `integration_test`. No se reportó resultado de build. |

## Criterios de aceptación

- **Preparar entorno Flutter:** Flutter estable y dependencias resueltas; la app puede ejecutarse para Android; los comandos de comprobación se pueden lanzar desde la raíz del proyecto. Registrar versiones o errores relevantes.
- **Flujo lista → lector → progreso:** la lista presenta las lecciones disponibles; seleccionar una abre el lector con su contenido; el usuario puede marcar una lección como completada y navegar de vuelta sin perder el contexto. El estado se refleja en la lista.
- **Persistencia con SharedPreferences:** el progreso y las preferencias acordadas se guardan localmente y se restauran tras cerrar y volver a abrir la app. Manejar valores ausentes con valores predeterminados; no añadir base de datos.
- **Ajustes mínimos:** existe una pantalla accesible desde la navegación; contiene solo preferencias básicas acordadas, y cualquier preferencia persistible conserva su valor al reiniciar la app.
- **Acerca de/licencia:** la pantalla atribuye la guía a Tae Kim, enlaza a `https://guidetojapanese.org` y comunica la licencia aplicable, incluyendo el uso no comercial y compartir derivados bajo la misma licencia. Verificar la licencia vigente antes de publicar; no añadir anuncios de pago ni compras dentro de la app.
- **Noto Sans JP:** la fuente está incluida en `assets`, declarada en la configuración de Flutter y aplicada al texto japonés; verificar visualmente kana y kanji y respetar la licencia de la fuente.
- **QA:** `dart format .`, `flutter analyze` y `flutter test` finalizan sin errores; verificar la navegación principal y ejecutar `flutter build apk` cuando el entorno lo permita. QA debe aprobar antes de cerrar o fusionar la tarea.
