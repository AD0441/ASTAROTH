# Documentación del sistema visual · ampliación 0.3

Fecha inicial: 2026-12-02. Actualización documental: 2026-12-03. Fuente revisada: `104da62c12d9812b04921b1f164b18f4164e998f`, con documentación local de evidencia en curso. Proyecto canónico: `/Users/sebastian/Desktop/CODEX/Aplicaciones_mias/ASTAROTH`.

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

- **Pasajes y referencia visible.** `PassageViews.swift:27–52` mantiene controles nativos, lista seleccionable y cobertura desplegable. El detalle cambia de dos columnas a apilado por debajo de 680 pt (`85–89`), conserva texto seleccionable y enlaces de origen (`112–118`), y pagina textos extensos en bloques de 12000 caracteres (`63–83,121–129`). La referencia se distingue mediante subrayado y conserva estilo primario de texto tras la corrección de contraste; el texto explica que sus grupos no prueban procedencia del pasaje completo (`90–99,127`). En el commit final queda un enlace de referencia visible y el resto en `DisclosureGroup`; los límites también se despliegan. Es reducción de densidad, no cambio de tokens.
- **Cuaderno.** `NotebookViews.swift:10–24` separa explícitamente la interpretación manual del hecho observado, con campo de revisor, editor, estado, marcador y guardado. `36–63` reutiliza título sistema, búsqueda, lista, estados vacíos e historial desplegable. El marco usa inset de 24 pt. La revisión estática acredita estos componentes; no acredita aún su recorrido con teclado o lector de pantalla.
- **Matriz.** `MatrixViews.swift:13–42` muestra búsqueda, ajuste por referencia, leyenda y desplazamiento horizontal/vertical. Sus celdas de 58 × 32 pt incluyen texto de estado, ayuda y etiqueta de accesibilidad (`45–55`); la intensidad no es el único canal de información. Pendiente, unión vacía y error se distinguen de cero. La explicación evita convertir Jaccard en probabilidad de copia. La tabla de frecuencia conserva denominadores y marca referencia (`57–69`). Su inset exterior es 24 pt.
- **Miniaturas raster.** `ResourcePreview.swift:13–21` limita la presentación a 200 × 120 pt, con proporción conservada, dimensiones, primer fotograma, progreso y ausencia de miniatura. `DimensionViews.swift:78–103` mantiene el recurso dentro de la tabla A/B, junto al hash, enlace de fuente y resultado de identidad binaria; declara que no hay comparación perceptual. `ResourceThumbnail.swift:11,28–30` utiliza actor e ImageIO con miniatura máxima de 256 píxeles. No se añadió una galería decorativa ni se convirtió la miniatura en una métrica.

## Comprobación de la corrección de contraste

La revisión visual detectó texto informativo en modo claro con contraste de 3.07:1. La única corrección visual de `104da62` cambia `.secondary` por `.primary` en 24 asignaciones de texto de `PassageViews.swift`, `NotebookViews.swift`, `MatrixViews.swift` y `ResourcePreview.swift`, incluida la porción subrayada presente en referencia. Se contrastó el diff del commit: no cambia tamaños, espaciados, controles, comportamiento, paleta de acento ni familia visual. Es una selección del rol semántico existente, sin crear tokens.

Tras esta corrección, el revisor independiente comunicó **disposición `ship` para la resolución del único hallazgo de contraste**, con las ocho capturas renovadas de `.impeccable/review/v03/`: pasajes claro/oscuro, mínimo claro, editor de anotación claro, cuaderno claro, matriz claro/oscuro y recursos claro. Los archivos observados son del 2026-12-03, entre 01:22 y 01:23 hora local. El pendiente anterior de recaptura queda resuelto. El revisor declaró el hallazgo resuelto, sin regresión visible del fix, y comunicó contrastes de 11.58:1 en pasaje claro, 8.18:1 en pasaje oscuro, 11.58:1 en matriz y 12.45:1 en cuaderno. Son mediciones atribuidas a su revisión de la muestra; este informe no las recalculó.

## Comprobación de necesidad de tokens

**No se requiere un nuevo sistema de tokens para esta ampliación.** Los nuevos componentes se expresan mediante colores semánticos, acento heredado, tipografía sistema y controles ya establecidos. Los tamaños de celda, límite raster, cambio de columnas y paginación son restricciones funcionales de cada vista; no justifican promover valores locales a reglas globales.

Se preservan los archivos existentes. No se añadió frontmatter, sidecar, rampas de color, snippets HTML/CSS ni tokens web. No se ejecutó detector web: sus hallazgos no proporcionarían un veredicto de conformidad nativa. Una eventual actualización documental global debe tratarse como trabajo explícito separado.

## Deriva anterior, separada de la ampliación

`DESIGN.md` prescribe inset de 24 pt y espacio de sección de 20 pt. Sin embargo, `ProjectView` y `ProjectDashboard` ya tenían inset de 28 pt y espacio de 22 pt **antes** del commit de integración `c3d49fb`. Se verificó en su padre `117540e2d930c32db470aa740d7d97da81884cfb` (`WorkspaceView.swift:83,126`; `DashboardViews.swift:12,45`). El código actual conserva esos valores (`WorkspaceView.swift:86,131`; `DashboardViews.swift:12,45`).

Es una discrepancia previa entre documentación y código. No se ha reparado, normalizado ni atribuido a la ampliación. También se conserva la enumeración documental incumbente de cuatro secciones, mientras el código incorpora Cuaderno y Matriz: esta extensión se registra aquí sin reescribir la autoridad existente.

## Artefacto y límites de la evidencia

Se comprobó por lectura la existencia del producto `/private/tmp/astaroth-stage.d0rVpo/Astaroth.app`: `CFBundleShortVersionString` 0.3.0, `CFBundleVersion` 4. SHA-256 del ejecutable observado: `1fc29382365e58a576eaf7f9d7422d74070317a5c4d89f8345d7cef7c130fd52`, coincidente con `docs/evidence/v03-package.json` y `docs/evidence/v03-qa-code-equivalence.json`.

La captura se realizó sobre QA aislada en `/private/tmp/astaroth-stage-qa-v03-contrast/Astaroth.app`, con caso sintético y preferencias separadas. El registro `docs/evidence/v03-qa-code-equivalence.json` vincula la fuente `104da62c12d9812b04921b1f164b18f4164e998f` y documenta 40 secciones respaldadas por archivo iguales, `allCompiledSectionsEqual: true` y UUID compilado `a6460f024f22338193076b3b15cf1038`. El identificador temporal de QA y la firma ad hoc difieren, por lo que los hashes completos de ambos ejecutables no son iguales. La evidencia permite vincular el código de las capturas al producto dentro del alcance de esa comprobación; no constituye una afirmación general de build reproducible.

**La disposición `ship` del revisor se limita a la resolución del hallazgo de contraste y a la muestra recapturada; no es aprobación exhaustiva de toda la UI.** Las capturas frescas reemplazan la evidencia anterior en renovación. El resultado no certifica paneles, cierre, navegación completa por teclado ni funcionamiento de VoiceOver. Este informe no ejecutó nuevos tests ni reemplaza sus registros, y el dictamen puntual no se convierte en certificación de accesibilidad de toda la app.

SHA-256 de `DESIGN.md` leído y preservado: `2b60f31b4f99a5e080a49a247675d00951d2c61378a852a7f738510d9d2ef748`. La única escritura de esta revisión es este informe; no se realizó commit ni operación remota.
