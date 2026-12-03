# Documentación del sistema visual · ampliación 0.3

Fecha: 2026-12-02. Revisión estática: `1731bc1ad932a454e7e61cc60087f9b940b8dd16`, con documentación local de alcance en curso. Proyecto canónico: `/Users/sebastian/Desktop/CODEX/Aplicaciones_mias/ASTAROTH`.

## Alcance y autoridad

Esta revisión aplica el recorrido documental de Impeccable a una extensión ordinaria de una app SwiftUI para macOS 14+. El modo sigue siendo **Operate**: incorporar documentos, comparar, abrir fuentes y registrar una revisión humana. El encargo mantiene la familia METATRON/NABERIUS/PAIMON/VAPULA/RAZIEL y su autoría; no autoriza reemplazar el mundo visual.

Se contrastaron `PRODUCT.md`, `DESIGN.md`, `docs/RELEASE_0_3.md`, `docs/STATUS.md`, `docs/REQUIREMENTS.md` y las cinco fuentes solicitadas. También se consultaron las entradas nativas de ventana, recursos y la revisión anterior a la integración de las nuevas vistas. El contexto del skill ya se había intentado cargar en esta sesión; tras el fallo de launcher/enlace simbólico se leyó directamente el contexto existente. No se repitió esa ejecución.

`DESIGN.md` continúa como autoridad visual incumbente. Este informe registra evidencia de implementación sin regenerar ni sustituir `DESIGN.md`, `.impeccable/design.json`, configuración, fuentes o `PRODUCT.md`.

## Comprobación de preservación del sistema

| Invariante | Evidencia contrastada | Conclusión estática |
|---|---|---|
| Estructura nativa | `WorkspaceView.swift:9–25`: `NavigationSplitView`, lista sidebar y nuevas entradas Cuaderno/Matriz. `AstarothApp.swift:15–25`: mínimo 940 × 640 pt e ideal 1240 × 820 pt. | La ampliación ocupa la navegación existente. Sidebar conservada en 210–260 pt (`WorkspaceView.swift:15`). |
| Superficies semánticas | `WorkspaceView.swift:44–46`: `controlBackgroundColor` y `windowBackgroundColor`. `MatrixViews.swift:35,52`: `textBackgroundColor` y `separatorColor`. | Continúa la adaptación de superficies por AppKit/SwiftUI. |
| Acento petróleo | `WorkspaceView.swift:7,63`: acento claro/oscuro y `.tint`. `MatrixViews.swift:51`: intensidad mediante `Color.accentColor.opacity(score * 0.25)`. | La matriz deriva el color de la identidad existente; no introduce otra paleta. Su escala cuantitativa es local a las celdas. |
| Tipografía y controles | Las nuevas vistas usan roles sistema (`largeTitle`, `title2`, `headline`, `body`, `callout`, `caption`), botones, campos, pickers, toggles, listas y desplegables. La matriz reserva monoespaciado para métricas (`MatrixViews.swift:50`). | Sin nuevas familias tipográficas, controles dibujados como sustitutos del sistema ni tratamiento editorial ajeno a la app. |
| Autoría y sello | `WorkspaceView.swift:70–79`: `AstarothMark`, ASTAROTH, «Creado por Sebastián Pastén F.» y enlace Ko-fi existente. | Se conserva el pie de familia y su autoría. |
| Profundidad y movimiento | En las cinco fuentes revisadas no aparecen sombras decorativas, materiales de vidrio propios ni animaciones personalizadas. | La ampliación mantiene el tratamiento funcional y semántico. Esto no constituye una afirmación sobre toda animación interna del sistema operativo. |

## Comprobación de las nuevas superficies

- **Pasajes y referencia visible.** `PassageViews.swift:27–52` mantiene controles nativos, lista seleccionable y cobertura desplegable. El detalle cambia de dos columnas a apilado por debajo de 680 pt (`85–89`), conserva texto seleccionable y enlaces de origen (`112–118`), y pagina textos extensos en bloques de 12000 caracteres (`63–83,121–129`). La referencia se distingue mediante subrayado y estilo secundario; el texto explica que sus grupos no prueban procedencia del pasaje completo (`90–99,127`). En el commit final queda un enlace de referencia visible y el resto en `DisclosureGroup`; los límites también se despliegan. Es reducción de densidad, no cambio de tokens.
- **Cuaderno.** `NotebookViews.swift:10–24` separa explícitamente la interpretación manual del hecho observado, con campo de revisor, editor, estado, marcador y guardado. `36–63` reutiliza título sistema, búsqueda, lista, estados vacíos e historial desplegable. El marco usa inset de 24 pt. La revisión estática acredita estos componentes; no acredita aún su recorrido con teclado o lector de pantalla.
- **Matriz.** `MatrixViews.swift:13–42` muestra búsqueda, ajuste por referencia, leyenda y desplazamiento horizontal/vertical. Sus celdas de 58 × 32 pt incluyen texto de estado, ayuda y etiqueta de accesibilidad (`45–55`); la intensidad no es el único canal de información. Pendiente, unión vacía y error se distinguen de cero. La explicación evita convertir Jaccard en probabilidad de copia. La tabla de frecuencia conserva denominadores y marca referencia (`57–69`). Su inset exterior es 24 pt.
- **Miniaturas raster.** `ResourcePreview.swift:13–21` limita la presentación a 200 × 120 pt, con proporción conservada, dimensiones, primer fotograma, progreso y ausencia de miniatura. `DimensionViews.swift:78–103` mantiene el recurso dentro de la tabla A/B, junto al hash, enlace de fuente y resultado de identidad binaria; declara que no hay comparación perceptual. `ResourceThumbnail.swift:11,28–30` utiliza actor e ImageIO con miniatura máxima de 256 píxeles. No se añadió una galería decorativa ni se convirtió la miniatura en una métrica.

## Comprobación de necesidad de tokens

**No se requiere un nuevo sistema de tokens para esta ampliación.** Los nuevos componentes se expresan mediante colores semánticos, acento heredado, tipografía sistema y controles ya establecidos. Los tamaños de celda, límite raster, cambio de columnas y paginación son restricciones funcionales de cada vista; no justifican promover valores locales a reglas globales.

Se preservan los archivos existentes. No se añadió frontmatter, sidecar, rampas de color, snippets HTML/CSS ni tokens web. No se ejecutó detector web: sus hallazgos no proporcionarían un veredicto de conformidad nativa. Una eventual actualización documental global debe tratarse como trabajo explícito separado.

## Deriva anterior, separada de la ampliación

`DESIGN.md` prescribe inset de 24 pt y espacio de sección de 20 pt. Sin embargo, `ProjectView` y `ProjectDashboard` ya tenían inset de 28 pt y espacio de 22 pt **antes** del commit de integración `c3d49fb`. Se verificó en su padre `117540e2d930c32db470aa740d7d97da81884cfb` (`WorkspaceView.swift:83,126`; `DashboardViews.swift:12,45`). El código actual conserva esos valores (`WorkspaceView.swift:86,131`; `DashboardViews.swift:12,45`).

Es una discrepancia previa entre documentación y código. No se ha reparado, normalizado ni atribuido a la ampliación. También se conserva la enumeración documental incumbente de cuatro secciones, mientras el código incorpora Cuaderno y Matriz: esta extensión se registra aquí sin reescribir la autoridad existente.

## Artefacto y límites de la evidencia

Se comprobó por lectura la existencia de `/private/tmp/astaroth-stage.XNQWeh/Astaroth.app`: `CFBundleShortVersionString` 0.3.0, `CFBundleVersion` 4. SHA-256 del ejecutable observado: `bd3afb2e5429762c408aa940382174285a572ea108c9a3c3a5b23bce064e75f0`. Esta identificación no demuestra por sí sola correspondencia reproducible con el commit ni validación visual.

**La validación visual final permanece pendiente.** Las capturas de `.impeccable/review/v03/` estaban en renovación porque la sesión de macOS volvió a bloquearse. No se usaron como prueba del estado final de `1731bc1`, ni se afirma aprobación visual, contraste medido, ausencia de truncamiento, navegación completa por teclado o funcionamiento de VoiceOver. Este informe no ejecutó nuevos tests ni reemplaza sus registros.

SHA-256 de `DESIGN.md` leído y preservado: `2b60f31b4f99a5e080a49a247675d00951d2c61378a852a7f738510d9d2ef748`. La única escritura de esta revisión es este informe; no se realizó commit ni operación remota.
