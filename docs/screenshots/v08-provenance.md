# Capturas nativas · ASTAROTH 0.8

Las 17 imágenes `v08-*.png` proceden de ventanas propias de ASTAROTH QA capturadas el 2026-12-10. No son imágenes generadas ni maquetas. Cada PNG incorpora este origen en sus metadatos; el escaneo de las 17 imágenes nuevas informa cero ausencias. Las capturas históricas conservan su registro anterior.

Código funcional: `95b62b54638d584cdedb236173d56e80df214a26`. La copia QA usa un identificador y firma distintos; sus 40 secciones Mach-O respaldadas por archivo y UUID coinciden con el ejecutable de producción. [Equivalencia](../evidence/v08-qa-code-equivalence.json).

Proyectos íntegramente sintéticos: `Revision-07-PDF.astaroth`, `Revision-07-Word-PDF.astaroth` y `Revision-06-Excel.astaroth`; el estado vacío no contiene documentos. Los nombres/versiones de esos ejemplos identifican su creación, no la versión del ejecutable. La captura de Excel muestra su resumen, no una prueba nueva de rangos ni de compatibilidad con editores.

Ventana amplia observada: 1380 × 860 pt, limitada por el escritorio anfitrión. Ventana mínima: 940 × 692 pt, con contenido mínimo declarado de 940 × 640 más chrome. Las capturas incluyen la sombra/transparencia exterior del sistema. La captura de ayuda incluye el popover abierto; el arnés excluye ventanas auxiliares invisibles de SwiftUI al elegirlo.

Arnés: [v08-ui-check.swift](../evidence/v08-ui-check.swift). Las imágenes documentan esos estados y tamaños; no certifican todos los controles, VoiceOver ni una correspondencia exacta de píxeles con la maqueta aprobada. Las diferencias y el cierre de revisión se registran en [RELEASE_0_8](../RELEASE_0_8.md).
