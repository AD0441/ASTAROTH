# Revisión documental · ASTAROTH 0.5

## Alcance y decisión

Revisión fresca del rol `impeccable_documenter`, siguiendo `agents/impeccable_documenter.toml` y `reference/document.md`. HEAD comprobado: `c6c6aa9`. Se leyeron `PRODUCT.md`, `DESIGN.md`, `Sources/AstarothApp/GlobalDashboard.swift`, `SpreadsheetViews.swift`, `ContextualHelp.swift` y `WorkspaceView.swift`. No se ejecutaron pruebas, inventarios ni inspección visual del binario; este pase acredita concordancia documental con el código muestreado, no empaquetado ni comportamiento renderizado.

La autorización recibida es una extensión ordinaria del mundo nativo Operate/Read: XLSX, resumen global y ayudas simples. No es una nueva identidad ni un cambio aprobado de sistema. Se preservan íntegros `DESIGN.md` y `PRODUCT.md`; no se genera sidecar ni se formalizan tokens nuevos. Única escritura: este informe.

## Evidencia de continuidad

- **Tesis y recorrido:** `PRODUCT.md:10–18` mantiene revisión local desde corpus y par hasta fuentes, anotación y exportación. El dashboard separa métodos, pares pendientes, cobertura y atención introducida por el revisor. No deriva un veredicto global de porcentajes heterogéneos.
- **Primer viewport:** `GlobalDashboard` comienza con título, guardado/exportación, nombre de proyecto y una cuadrícula textual de archivos, pares, cobertura y revisión manual. La siguiente sección ofrece métodos y pares revisables. La altura real de ese primer viewport requiere comprobación renderizada; aquí se constata el orden del código.
- **Superficies y forma:** `WorkspaceView:9–15,44–46,63` conserva `NavigationSplitView`, lista sidebar, fondos `NSColor` y tinte adaptativo. El resumen emplea `Grid`, `Table`, separadores y controles estándar. XLSX usa métricas en cuadrícula, lista/inspector en `HSplitView` y tabla de celdas con acción «Origen». No introduce tarjetas decorativas ni elevación personalizada en las vistas muestreadas.
- **Jerarquía:** títulos `.largeTitle` y `.title2` semibold; introducción `.title3`; texto de sistema; `.caption` para denominadores, estados y límites; cifras con `.monospacedDigit()`. El uso de tipografía del sistema corresponde al mundo nativo existente, no a una sustitución de la identidad por una cara display genérica.
- **Ayuda contextual:** `ContextualHelp.swift:121–143` utiliza SF Symbol `questionmark.circle`, etiqueta accesible, tooltip y popover de sistema. Explicación, ejemplo y límite permanecen próximos al método; cierre accesible y Escape. El glifo es un control nativo autorizado, no un icono tipográfico ornamental.
- **Lectura verificable:** XLSX presenta cachés sin recalcular, métodos separados, denominadores, estado parcial, ubicación original y límites de la tabla. Las ayudas distinguen N/D, pendiente y error; mantienen autoría e interpretación humana fuera del resultado calculado.

## Resumen del sistema · cinco líneas

1. **Paleta:** superficies semánticas macOS y petróleo adaptativo; código claro RGB (0.137, 0.29, 0.376), oscuro (0.51, 0.71, 0.77), con sello geométrico propio.
2. **Tipo:** sistema nativo; largeTitle/title2 semibold, title3/headline/body, caption/callout y cifras monoespaciadas según función.
3. **Regla de fuentes:** cada hallazgo se revisa en su contexto; coincidencia y anotación manual mantienen autoridades distintas.
4. **Regla de métodos:** bruto/ajustado, denominadores y cobertura explícitos; ningún índice global mezcla texto, fórmulas e imágenes.
5. **Regla de forma:** sidebar, tablas, listas e inspectores nativos; profundidad y controles del sistema, sin tarjetas ni animación decorativa añadidas.

## Deriva y defectos no canonizados ni reparados

- `DESIGN.md` conserva su formato previo con encabezados españoles y sin frontmatter canónico; la ausencia de `.impeccable/design.json` fue declarada preexistente en el encargo. No se migra el sistema documental durante una extensión ordinaria ni se inventa una traducción HTML/CSS del sistema SwiftUI.
- `DESIGN.md:4` enumera cuatro destinos; el switch actual también contempla Cuaderno y Matriz (`WorkspaceView:24–25`). Es cobertura documental incompleta, no autorización para reescribir el sistema.
- `DESIGN.md:7` declara oscuro `#82B4C4`; los decimales del código equivalen aproximadamente a `#82B5C4` al redondear a sRGB de 8 bits. Se registra la diferencia de un canal sin legitimar uno de los valores como nueva norma ni modificar la fuente vigente.
- La rampa observada incluye largeTitle/title2/title3 y subheadline/callout además del listado breve de `DESIGN.md`. Los valores concretos de ancho de tabla (320/380 pt), ayuda (350 pt) y escala local no se promueven a tokens globales: son decisiones de componentes, no evidencia suficiente de una escala reutilizada.
- No se detectó un nuevo defecto de identidad en el muestreo. Contraste, recorte, navegación por teclado y apariencia clara/oscura renderizados quedan fuera de este pase; no se los presenta como verificados. Tampoco se certifica el binario `dist/Astaroth.app`, cuyo empaquetado final es trabajo paralelo del agente principal.

**Resultado:** sistema incumbente preservado; las nuevas superficies son compatibles con él según el código revisado. Los desajustes documentales anteriores se reportan y quedan sin reparar por el alcance explícito, sin convertirlos en doctrina de diseño.

**Confirmación posterior — `bd2178a`:** inspeccionado únicamente el diff de `GlobalDashboard.swift`. Reduce en total 50 pt los mínimos de cinco columnas (90/90/85/85/110 pt), conserva sus anchos ideales y la acción Revisar de 65 pt; no cambia paleta, tipografía, superficies ni reglas del sistema. El pase mantiene vigencia estática, sin nueva inspección renderizada ni cambios a DESIGN.md.
