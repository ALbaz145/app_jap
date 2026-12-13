# Proyecto: Tae Kim's Guide → App Android (Flutter)

## Objetivo
Adaptar "Tae Kim's Guide to Learning Japanese" a una app móvil Android con Flutter.

## Licencia del contenido (obligatorio)
La guía se distribuye bajo Creative Commons BY-NC-SA. Reglas:
- Atribuir a Tae Kim con enlace al original en la pantalla "Acerca de".
- Uso no comercial (sin anuncios de pago ni compras dentro de la app).
- Compartir derivados con la misma licencia.
- Verificar la licencia vigente en https://guidetojapanese.org antes de publicar.

## Stack
- Flutter estable, Dart, Android como objetivo.
- Gestión de estado: Riverpod.
- Navegación: go_router.
- Contenido: archivos Markdown/JSON en `assets/content/`.
- Persistencia inicial: shared_preferences. Base de datos solo si el Database Manager la aprueba.
- Fuente japonesa: Noto Sans JP (incluida en assets).

## Estructura
```
lib/
  core/        # tema, rutas, utilidades
  data/        # repositorios, modelos, fuentes de datos
  features/    # lessons, reader, progress, settings
  ui/          # widgets compartidos
test/
integration_test/
assets/content/
```

## Reglas globales
1. Todo cambio ocurre en una rama nueva creada por DevOps. Nunca trabajar en `main`.
2. Toda tarea entra por el Project Manager.
3. Ningún cambio se da por terminado sin que QA lo apruebe.
4. Commits con formato Conventional Commits: `feat:`, `fix:`, `docs:`, `test:`, `chore:`, `refactor:`.
5. Antes de cerrar una tarea: `dart format .`, `flutter analyze`, `flutter test` sin errores.
6. Código y commits en inglés. Comunicación con el usuario en español.
