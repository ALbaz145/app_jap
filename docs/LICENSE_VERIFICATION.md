# Verificación documental de licencias

**Alcance:** JP-005 / [issue #7](https://github.com/ALbaz145/app_jap/issues/7)  
**Consulta de fuentes:** 16 de diciembre de 2026  
**Estado:** verificación documental registrada; pendiente de revisión final antes de publicar.

## Guía de Tae Kim

La página de introducción de la guía declara que el trabajo se publica bajo una licencia Creative Commons Attribution-Noncommercial-Share Alike, sin especificar versión ni jurisdicción. Por ello, el proyecto usa únicamente la denominación genérica **Creative Commons Attribution-NonCommercial-ShareAlike (CC BY-NC-SA)** y no atribuye una versión o jurisdicción concreta. La licencia vigente debe confirmarse antes de publicar.

- [Introducción oficial de Tae Kim](https://guidetojapanese.org/learn/grammar) — declara la licencia Attribution-Noncommercial-Share Alike.
- [Información oficial de Creative Commons sobre sus licencias](https://creativecommons.org/share-your-work/cclicenses/) — referencia general; no identifica una versión o jurisdicción específica para el contenido de la guía.
- En el proyecto, `assets/content/LICENSE.md` registra autoría, origen, licencia y modificaciones. Los avisos de las lecciones atribuyen a Tae Kim, enlazan la guía y la licencia, e indican cambios. La pantalla «Acerca de» muestra la atribución y el enlace a la licencia (`lib/l10n/app_localizations_en.dart`).

**Comprobación de condiciones en el proyecto:** la app se declara no comercial; la descripción de licencia comunica que las adaptaciones se distribuyen bajo la misma licencia. Por tanto, la atribución está presente y las condiciones NC/SA están reflejadas en la documentación y la interfaz revisadas.

## Fuente Noto Sans JP

La fuente empaquetada (`assets/fonts/NotoSansJP-VF.ttf`) está acompañada por `assets/fonts/OFL.txt`, que identifica la **SIL Open Font License, versión 1.1**. La licencia permite incluir y redistribuir la fuente con software si se conservan el aviso de copyright y la licencia; prohíbe vender la fuente por sí sola y establece condiciones para nombres reservados y versiones modificadas.

- [Archivo de fuente Noto Sans JP en el repositorio oficial Noto CJK](https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/Variable/TTF/Subset/NotoSansJP-VF.ttf).
- [OFL de Noto Sans JP en el repositorio oficial Google Fonts](https://raw.githubusercontent.com/google/fonts/main/ofl/notosansjp/OFL.txt).
- [Texto y FAQ oficiales de SIL OFL](https://openfontlicense.org/) (la copia incluida en el proyecto también enlaza a [scripts.sil.org/OFL](https://scripts.sil.org/OFL)).

La licencia está incluida junto con la fuente en el proyecto. La atribución/origen y el archivo de licencia quedan así disponibles en el paquete fuente.

## Pendiente

Esta nota registra los textos de licencia consultados y los avisos presentes en el repositorio; **no constituye una opinión legal ni aprobación final para publicar**. La revisión final debe confirmar la licencia vigente indicada por Tae Kim y que el paquete/distribución conserva los avisos requeridos para ambos recursos. JP-005 e issue #7 permanecen abiertos hasta esa revisión.
