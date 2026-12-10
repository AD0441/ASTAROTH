# Revisión de documentación visual · ASTAROTH 0.8

Actualización autorizada por el rediseño completo aprobado en `.impeccable/briefs/redesign-v08.md`. El primer pase fusionó el sistema anterior con la implementación funcional `71e5b11cd0fc000257ea302b281b2f4c075c645f`. Tras el rebuild solicitado por el finisher, este registro y el sistema actual describen `95b62b54638d584cdedb236173d56e80df214a26`, manteniendo modo Operate, superficies nativas, marca propia, autoría y Ko-fi. No se cambió código, producto, esquema, parsers, motor ni pruebas.

## Fuentes contrastadas

- `PRODUCT.md`, `DESIGN.md` previo, `AGENTS.md`, `docs/STATUS.md`, `docs/REQUIREMENTS.md` y contrato v08.
- `ReviewDesign.swift`, `WorkspaceView.swift`, `AstarothApp.swift`, `BrandMark.swift`, `ComparisonHeader.swift`, `PassageBrowser.swift`, `DocumentViews.swift`, `ComparisonViews.swift`, `NotebookViews.swift`, `MatrixViews.swift`, `GlobalDashboard.swift`, `ReviewControls.swift`, `EvidenceSourcePanels.swift`, `ComparisonTabs.swift`, `PassageViews.swift` y `PDFReviewViews.swift`.
- Capturas visualizadas en el primer pase: `.impeccable/review/v08/comparison-wide-light.png`, `comparison-dark.png`, `matrix-minimum-light.png`. No se usaron capturas de `before-fix` para establecer el sistema actual. El margen negro exterior corresponde al área transparente/sombra de la captura nativa, no a contenido vacío de la app.
- `docs/evidence/v08-bounds-matrix.txt`: PASS_BOUND de sello, Proyecto, Matriz, título y exportación en la captura mínima; ventana observada 940 × 692 con chrome. El mínimo de contenido declarado en SwiftUI es 940 × 640 pt; ambos datos describen capas distintas.
- `docs/evidence/v08-qa-code-equivalence.json`: 40 secciones Mach-O respaldadas por archivo idénticas y UUID coincidente entre producción y QA. `review-correctness.md`: conserva el dictamen original y añade aprobación estática explícita de `95b62b5` y de su composición final. Son evidencia existente, no pruebas ejecutadas por este pase documental.

## Cambios documentales

- `DESIGN.md`: frontmatter con tokens explícitos reales y ocho apartados canónicos. Actualizados cuatro destinos históricos a seis, tamaño predeterminado a 1380 × 880 pt y columna lateral a 190 / 205 / 245 pt. Conservados mínimo de contenido, familia, autoría, apoyo voluntario e integridad de fuentes.
- `.impeccable/design.json`: sidecar versión 2 nuevo; conserva metadatos, APIs semánticas nativas, ocho patrones de componentes, geometría local y narrativa idéntica al Markdown. No duplica primitivos ni presenta equivalentes CSS como si fueran componentes de la app. La lista `components` de HTML queda vacía deliberadamente; el catálogo real está en `extensions.nativeComponents`.
- No se fijan colores de fondo/selección tomados de píxeles, rampas tonales inventadas, tamaños de roles semánticos, sombras ni animaciones que la app no define. El uso de tipografía del sistema y SF Symbols sigue el mundo macOS expresamente aprobado y no constituye una desviación de marca.

## Hallazgos y límite de este pase

La versión anterior carecía de tokens legibles por máquina y del sidecar, y sus cuatro destinos y tamaño ideal ya no correspondían al código. Se corrigió únicamente esa documentación. `docs/STATUS.md` conserva estado histórico 0.7 y PRODUCT aún registra 0.8 en implementación; ese material queda fuera del límite autorizado y no se modifica.

No se canonizan defectos de chrome ni las antiguas capturas anteriores a la corrección de geometría. Según el flujo principal, el usuario aceptó cabecera y pie; la aprobación del primer viewport sigue pendiente y el gate hero permanece abierto al 59,6 % tras tres mediciones. La revisión integral del finisher continúa por separado. Este documento no declara finisher aprobado, publicación ni entrega final. Las pruebas Debug/Release y CI reportadas por el flujo principal no se reejecutan para un cambio documental. Cambios materiales posteriores de código requieren revisar de nuevo la evidencia y el sistema registrado.

## Validación ejecutada

Parseo YAML con PyYAML y JSON con la biblioteca estándar: correctos. Referencias del frontmatter resueltas; ocho apartados canónicos en orden; narrativa, reglas y listas del sidecar verificadas literalmente contra DESIGN.md. `git diff --check` sin errores. Archivos escritos por este pase: únicamente los tres indicados arriba.

## Revisión posterior al rebuild de Comparación

Fuente documental actual: `95b62b54638d584cdedb236173d56e80df214a26`. Se leyeron de nuevo `ComparisonTabs.swift`, `ComparisonHeader.swift`, `PassageBrowser.swift` y `PassageViews.swift`. La solicitud del finisher motivó una reconstrucción de la composición; este pase conserva la historia anterior y sustituye el umbral obsoleto de 860 pt / inspector 380 pt por la decisión única del padre, al menos 960 × 640 pt locales en modo Pasajes con selección efectiva.

Se documentan la columna izquierda de métricas/análisis/tabla/detalle, el inspector continuo derecho desde las métricas hasta el pie del trabajo, su ancho máximo de 360 pt, las tablas de 128/80 pt, y detalle antes del origen plegable en compacto. El menú de lectura ofrece Pasajes, Vista A/B y Fichas de texto. Modo, filtro y lado del origen permanecen en el padre. Abrir origen A/B y Anotar en cuaderno preceden los textos; anotar usa scrollTo hacia el editor real. El texto A/B se presenta antes de la explicación. Los tokens explícitos y roles nativos se conservan porque no cambiaron.

Se visualizaron las capturas rehechas `comparison-wide-light.png`, `comparison-minimum-light.png` y `comparison-dark.png` en las mismas rutas v08. Muestran el inspector continuo amplio, el detalle compacto y los tratamientos claro/oscuro descritos; su inspección documental no equivale a aprobar el workflow ni el gate de primer viewport. Las demás catorce capturas rehechas fueron informadas por el flujo principal, sin repetir su revisión visual completa en este pase.

`v08-qa-code-equivalence.json` identifica la fuente 95 y declara 40 secciones respaldadas por archivo idénticas y UUID coincidente. La revisión de corrección ya incluye su dictamen estático para 95. El flujo principal informa 140 pruebas Debug/Release y CI en progreso al solicitar este pase; aquí no se reejecutaron ni se convirtió ese estado en un resultado final de CI. Los bounds de Comparación/Matriz se conservan como evidencia geométrica existente, sin atribuir por inferencia una nueva ejecución.

Huellas SHA-256 de las capturas inspeccionadas en este pase:

- `comparison-wide-light.png`: `67ad206a5b2acb39a46c164dffadf159758c85b2be01bc61d3feab3e997455b5`
- `comparison-minimum-light.png`: `5299a9f7a162f8c9c2aad9d6f2345ad9bab0cabfb1b7ea6da6b11561922f9a17`
- `comparison-dark.png`: `5b34a068b784cf73b28d541f0c4e8bd8b3407361dc78f164347d29e2dd335667`

Validación documental repetida tras el rebuild: YAML/JSON válidos, referencias resueltas, ocho secciones canónicas en orden, narrativa sincronizada y fuente 95 verificada. Los umbrales obsoletos solo permanecen en la historia de esta revisión. `git diff --check` sin errores. No se ejecutaron pruebas de producto en este pase.
