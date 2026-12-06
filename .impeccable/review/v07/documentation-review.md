# Revisión documental 0.7

No changes — se conserva el sistema macOS Operate incumbente. No se modifican DESIGN.md, PRODUCT.md ni .impeccable/design.json. Base funcional comprobada: ebeb11e. La extensión PDF y Word/PDF continúa la familia existente; no requiere un mundo ni tokens nuevos.

1. Paleta: fondos, texto y separadores semánticos AppKit; petróleo adaptativo heredado de WorkspaceView. El amarillo translúcido de PDFKit identifica la selección verificada sobre la página: es un estado contextual de lectura, no un nuevo acento global.
2. Tipografía: jerarquía sistema SwiftUI; title2 semibold en Origen PDF, headline en fuentes y pasajes, body/callout para lectura y límites, caption para ubicación y cobertura; hash monoespaciado y cifras monoespaciadas donde ayudan.
3. Composición: listas, inspectores, controles y popovers nativos; visor PDFKit contenido en NSViewRepresentable. Insets 20 en pasajes y ayuda, 24 en inspector; sin nuevas sombras o material propio en las fuentes revisadas.
4. Adaptación: PassageDetail muestra A/B horizontal desde 620 pt y consecutivo por debajo; ReviewControls usa ViewThatFits. Página original y texto extraído conservan identificación; DOCX mantiene texto verificable sin paginación inventada.
5. Reglas observadas: fuentes, bases y referencia explícitas; anterior/siguiente, zoom acotado, lectura seleccionable, detalles plegables, ayudas con ejemplo y límite, y error de resaltado verificable. Son continuidad de reglas de interacción, no nuevos tokens normativos.

Fuentes comprobadas: DESIGN.md, PRODUCT.md, docs/RELEASE_0_7.md (THESIS, OWN-WORLD, STORY, FIRST VIEWPORT y FORM); Sources/AstarothApp/PDFReviewViews.swift, PassageViews.swift, ReviewControls.swift, ContextualHelp.swift, AstarothApp.swift y WorkspaceView.swift; revisión documental previa .impeccable/review/v06/documentation-review.md. También se leyeron el rol impeccable_documenter.toml y reference/document.md completos. Revisión de código fuente únicamente: no se realizaron capturas, validación renderizada ni nuevas pruebas en este pase.

Drift no canonizado ni reparado: DESIGN.md enumera cuatro destinos frente a seis en WorkspaceView, carece de frontmatter y de sidecar .impeccable/design.json, y sus hex de acento difieren aproximadamente un nivel RGB de los valores decimales existentes. Son diferencias preexistentes fuera del alcance de esta extensión ordinaria; registrarlas no autoriza reemplazar el sistema ni convertirlas en reglas nuevas.
