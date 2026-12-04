# Revisión documental 0.6

No changes — se preserva el sistema incumbente macOS Operate; no se modificaron PRODUCT.md, DESIGN.md, tokens ni código. Base funcional inspeccionada: a5109a8.

1. Paleta: fondos, texto y separadores semánticos AppKit; petróleo adaptativo heredado de WorkspaceView.swift, reutilizado mediante accentColor en la cuadrícula Excel.
2. Tipografía: sistema SwiftUI; title2 semibold para títulos de las nuevas superficies, headline para fuentes, callout/body para lectura, caption para bases; cifras monoespaciadas en métricas y hash monoespaciado dentro de procedencia.
3. Composición: dashboard con Table nativa, inset 24 y ancho máximo 1180; detalles en DisclosureGroup. Se conserva la familia de listas, tablas e inspectores.
4. Adaptación: EvidenceSourcePanels y SpreadsheetRangeView usan ViewThatFits para pasar de A/B horizontal a consecutivo; controles Picker, TextField y Button nativos; sin nuevas sombras ni material propio en las muestras.
5. Reglas observadas: fuentes y denominadores explícitos, N/D diferenciado, lectura seleccionable, procedencia técnica plegable y celdas con símbolo y texto además del acento. Son extensiones de la interacción establecida, no tokens nuevos.

Fuentes comprobadas: PRODUCT.md, DESIGN.md, docs/RELEASE_0_6.md (THESIS, OWN-WORLD, STORY, FIRST VIEWPORT, FORM), Sources/AstarothApp/{WorkspaceView,DashboardViews,GlobalDashboard,SpreadsheetRangeViews,EvidenceSourcePanels,ReviewControls}.swift. TextCoverageView reside en ReviewControls.swift; GlobalDashboard es el nombre real de la vista. AGENTS.md, docs/STATUS.md y docs/REQUIREMENTS.md consultados para restricciones y contexto.

Drift no canonizado ni reparado: DESIGN.md enumera cuatro destinos frente a seis en WorkspaceView; carece de frontmatter y de .impeccable/design.json; el acento decimal existente difiere aproximadamente un nivel RGB de los hex documentados (especialmente oscuro). Son diferencias preexistentes fuera de esta extensión ordinaria; no justifican redefinir el sistema ni legitimar defectos. Revisión de código fuente únicamente, sin afirmar validación renderizada, accesibilidad ejecutada ni nuevos resultados de pruebas.
